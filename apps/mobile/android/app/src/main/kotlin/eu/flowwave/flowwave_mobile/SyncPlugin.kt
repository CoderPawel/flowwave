package eu.flowwave.flowwave_mobile

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

/**
 * The sync bridge of decision 0021: whether Android has a validated internet
 * connection (ACCESS_NETWORK_STATE, a normal permission), a lock shared by
 * every Flutter engine in this process, and the background sync job. Nothing
 * about the network is returned except one boolean.
 *
 * [onBackgroundFinished] is set for the headless engine of [SyncWorker],
 * which waits for the Dart side to report back.
 */
class SyncPlugin(
    private val onBackgroundFinished: ((ok: Boolean, nextDelayMs: Long?) -> Unit)? = null,
) : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private lateinit var channel: MethodChannel
    private lateinit var events: EventChannel
    private lateinit var context: Context
    private var sink: EventChannel.EventSink? = null
    private var callback: ConnectivityManager.NetworkCallback? = null
    private val main = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
        events = EventChannel(binding.binaryMessenger, NETWORK_CHANNEL)
        events.setStreamHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        events.setStreamHandler(null)
        stopListening()
        if (foregroundChannel === channel) foregroundChannel = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        foregroundChannel = channel
    }

    override fun onDetachedFromActivityForConfigChanges() {}

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        foregroundChannel = channel
    }

    override fun onDetachedFromActivity() {
        if (foregroundChannel === channel) foregroundChannel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isOnline" -> result.success(isOnline())
            "tryLock" -> {
                val name = call.argument<String>("name")
                val leaseMs = call.argument<Number>("leaseMs")?.toLong()
                if (name == null || leaseMs == null || leaseMs <= 0) {
                    result.error("invalid_argument", null, null)
                } else {
                    result.success(ProcessLocks.tryAcquire(name, leaseMs, call.argument<String>("token")))
                }
            }
            "unlock" -> {
                val name = call.argument<String>("name")
                val token = call.argument<String>("token")
                if (name != null && token != null) ProcessLocks.release(name, token)
                result.success(null)
            }
            "scheduleBackgroundSync" -> {
                val delayMs = call.argument<Number>("delayMs")?.toLong() ?: 0L
                SyncWorker.schedule(context, delayMs, append = false)
                result.success(null)
            }
            "cancelBackgroundSync" -> {
                SyncWorker.cancel(context)
                result.success(null)
            }
            "backgroundFinished" -> {
                onBackgroundFinished?.invoke(
                    call.argument<Boolean>("ok") == true,
                    call.argument<Number>("nextDelayMs")?.toLong(),
                )
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        val manager = context.getSystemService(ConnectivityManager::class.java) ?: return
        val networkCallback = object : ConnectivityManager.NetworkCallback() {
            override fun onCapabilitiesChanged(network: Network, capabilities: NetworkCapabilities) = post()
            override fun onLost(network: Network) = post()
            override fun onUnavailable() = post()
        }
        callback = networkCallback
        try {
            manager.registerDefaultNetworkCallback(networkCallback)
        } catch (error: RuntimeException) {
            // Too many callbacks or no permission: Dart then treats the
            // network as available and maps failures as usual.
            callback = null
        }
    }

    override fun onCancel(arguments: Any?) {
        stopListening()
    }

    private fun post() {
        main.post { sink?.success(isOnline()) }
    }

    private fun stopListening() {
        val manager = context.getSystemService(ConnectivityManager::class.java)
        callback?.let { registered ->
            try {
                manager?.unregisterNetworkCallback(registered)
            } catch (error: IllegalArgumentException) {
                // Already unregistered.
            }
        }
        callback = null
        sink = null
    }

    private fun isOnline(): Boolean {
        val manager = context.getSystemService(ConnectivityManager::class.java) ?: return true
        val capabilities = manager.getNetworkCapabilities(manager.activeNetwork) ?: return false
        return capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
            capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
    }

    companion object {
        const val CHANNEL = "eu.flowwave/sync"
        const val NETWORK_CHANNEL = "eu.flowwave/sync/network"

        /** The channel of the engine showing FlowWave, while there is one. */
        @Volatile
        var foregroundChannel: MethodChannel? = null
            private set
    }
}

/**
 * Leases shared by every engine in the process. A holder that dies without
 * unlocking blocks the others only until its lease ends.
 */
internal object ProcessLocks {
    private data class Hold(val token: String, val untilElapsedMs: Long)

    private val holds = HashMap<String, Hold>()

    @Synchronized
    fun tryAcquire(name: String, leaseMs: Long, token: String?): String? {
        val now = SystemClock.elapsedRealtime()
        val current = holds[name]
        val free = current == null || current.untilElapsedMs <= now
        if (!free && current?.token != token) return null
        val granted = if (free) UUID.randomUUID().toString() else current!!.token
        holds[name] = Hold(granted, now + leaseMs)
        return granted
    }

    @Synchronized
    fun release(name: String, token: String) {
        if (holds[name]?.token == token) holds.remove(name)
    }
}
