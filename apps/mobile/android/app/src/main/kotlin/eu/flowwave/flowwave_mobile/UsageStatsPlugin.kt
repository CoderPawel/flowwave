package eu.flowwave.flowwave_mobile

import android.Manifest
import android.app.Activity
import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * The usage statistics bridge of decision 0019. Read-only. Of each usage
 * event it returns the type, the time and, for activity events only, the
 * package name; class names, notifications, shortcuts and every other event
 * type are never read. Package names leave this class only for the Dart
 * aggregation, which maps them to a category and discards them. Errors carry
 * a stable code and no message.
 *
 * [onBackgroundFinished] is set for the headless engine of
 * [UsageCollectionWorker], which waits for the Dart side to report back.
 */
class UsageStatsPlugin(
    private val onBackgroundFinished: ((Boolean) -> Unit)? = null,
) : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {

    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private var activity: Activity? = null
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        if (foregroundChannel === channel) foregroundChannel = null
        scope.cancel()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        foregroundChannel = channel
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
        if (foregroundChannel === channel) foregroundChannel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "hasUsageAccess" -> result.success(hasUsageAccess())
            "openUsageAccessSettings" -> result.success(openUsageAccessSettings())
            "queryEvents" -> queryEvents(call, result)
            "systemPackages" -> result.success(systemPackages())
            "declaredCategories" -> declaredCategories(call, result)
            "scheduleBackgroundCollection" -> {
                UsageCollectionWorker.schedule(context)
                result.success(null)
            }
            "cancelBackgroundCollection" -> {
                UsageCollectionWorker.cancel(context)
                result.success(null)
            }
            "backgroundFinished" -> {
                onBackgroundFinished?.invoke(call.argument<Boolean>("ok") == true)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun hasUsageAccess(): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        }
        if (mode == AppOpsManager.MODE_DEFAULT) {
            return context.checkCallingOrSelfPermission(Manifest.permission.PACKAGE_USAGE_STATS) ==
                PackageManager.PERMISSION_GRANTED
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    /** FlowWave's own page where the phone has one, otherwise the list of apps. */
    private fun openUsageAccessSettings(): Boolean {
        val intents = listOf(
            Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS, Uri.parse("package:${context.packageName}")),
            Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS),
        )
        for (intent in intents) {
            try {
                val current = activity
                if (current != null) {
                    current.startActivity(intent)
                } else {
                    context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                }
                return true
            } catch (_: ActivityNotFoundException) {
                // Try the general list next.
            } catch (_: SecurityException) {
                // Try the general list next.
            }
        }
        return false
    }

    private fun queryEvents(call: MethodCall, result: MethodChannel.Result) {
        val from = call.argument<Number>("from")?.toLong()
        val to = call.argument<Number>("to")?.toLong()
        if (from == null || to == null || to < from) {
            result.error("invalid_arguments", null, null)
            return
        }
        if (!hasUsageAccess()) {
            result.error("no_access", null, null)
            return
        }
        scope.launch {
            try {
                result.success(withContext(Dispatchers.IO) { readEvents(from, to) })
            } catch (_: SecurityException) {
                result.error("no_access", null, null)
            } catch (_: Exception) {
                result.error("read_failed", null, null)
            }
        }
    }

    /** Compact columns: one list of packages and parallel arrays per event. */
    private fun readEvents(from: Long, to: Long): Map<String, Any> {
        val manager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val events = manager.queryEvents(from, to)
        val event = UsageEvents.Event()
        val packages = ArrayList<String>()
        val packageIndex = HashMap<String, Int>()
        val types = ArrayList<Int>()
        val times = ArrayList<Long>()
        val indexes = ArrayList<Int>()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val type = event.eventType
            if (type !in EVENT_TYPES) continue
            types.add(type)
            times.add(event.timeStamp)
            indexes.add(
                if (type in ACTIVITY_EVENTS) {
                    packageIndex.getOrPut(event.packageName) {
                        packages.add(event.packageName)
                        packages.size - 1
                    }
                } else {
                    -1
                },
            )
        }
        return mapOf(
            "packages" to packages,
            "types" to types.toIntArray(),
            "times" to times.toLongArray(),
            "packageIndexes" to indexes.toIntArray(),
        )
    }

    /** Home screen apps, visible through the HOME intent in the manifest's queries. */
    private fun systemPackages(): Map<String, Any> {
        val home = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        val launchers = context.packageManager.queryIntentActivities(home, 0)
            .map { it.activityInfo.packageName }
            .distinct()
        return mapOf("own" to context.packageName, "launchers" to launchers)
    }

    private fun declaredCategories(call: MethodCall, result: MethodChannel.Result) {
        val packages = call.argument<List<String>>("packages") ?: emptyList()
        val manager = context.packageManager
        val categories = HashMap<String, String>()
        for (name in packages) {
            val info = try {
                manager.getApplicationInfo(name, 0)
            } catch (_: PackageManager.NameNotFoundException) {
                // Not visible to FlowWave or uninstalled: stays "other".
                continue
            }
            categoryName(info)?.let { categories[name] = it }
        }
        result.success(categories)
    }

    private fun categoryName(info: ApplicationInfo): String? = when (info.category) {
        ApplicationInfo.CATEGORY_GAME -> "game"
        ApplicationInfo.CATEGORY_VIDEO -> "video"
        ApplicationInfo.CATEGORY_SOCIAL -> "social"
        ApplicationInfo.CATEGORY_MAPS -> "maps"
        ApplicationInfo.CATEGORY_PRODUCTIVITY -> "productivity"
        else -> {
            @Suppress("DEPRECATION")
            if (info.flags and ApplicationInfo.FLAG_IS_GAME != 0) "game" else null
        }
    }

    companion object {
        const val CHANNEL = "eu.flowwave/usage_stats"

        /** The channel of the engine showing FlowWave, while there is one. */
        @Volatile
        var foregroundChannel: MethodChannel? = null
            private set

        // Activity resumed, paused and stopped; screen interactive and
        // non-interactive; keyguard shown and hidden; device shutdown and
        // startup. The numbers are UsageEvents.Event constants, some of which
        // are not defined before Android 10.
        private val EVENT_TYPES = setOf(1, 2, 15, 16, 17, 18, 23, 26, 27)
        private val ACTIVITY_EVENTS = setOf(1, 2, 23)
    }
}
