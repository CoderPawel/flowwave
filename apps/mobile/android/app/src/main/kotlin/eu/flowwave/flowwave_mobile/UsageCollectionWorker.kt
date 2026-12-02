package eu.flowwave.flowwave_mobile

import android.content.Context
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit
import kotlin.coroutines.resume
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull

/**
 * The periodic device usage collection of decision 0019: every three hours,
 * only when the battery is not low, without network. When FlowWave is
 * running, the running app collects, so only one engine opens the database;
 * otherwise a headless Flutter engine runs `deviceUsageBackgroundMain`.
 * Never retried on its own: the next period runs again.
 */
class UsageCollectionWorker(
    context: Context,
    params: WorkerParameters,
) : CoroutineWorker(context, params) {

    override suspend fun doWork(): Result {
        withTimeoutOrNull(TimeUnit.MINUTES.toMillis(TIMEOUT_MINUTES)) {
            withContext(Dispatchers.Main) {
                val running = UsageStatsPlugin.foregroundChannel
                if (running != null) collectInRunningApp(running) else collectHeadless()
            }
        }
        return Result.success()
    }

    private suspend fun collectInRunningApp(channel: MethodChannel) =
        suspendCancellableCoroutine { continuation ->
            channel.invokeMethod(
                "collect",
                null,
                object : MethodChannel.Result {
                    override fun success(result: Any?) = finish()
                    override fun error(code: String, message: String?, details: Any?) = finish()
                    override fun notImplemented() = finish()

                    private fun finish() {
                        if (continuation.isActive) continuation.resume(Unit)
                    }
                },
            )
        }

    private suspend fun collectHeadless() {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(applicationContext)
        loader.ensureInitializationComplete(applicationContext, null)
        val finished = CompletableDeferred<Boolean>()
        val engine = FlutterEngine(applicationContext)
        try {
            engine.plugins.add(UsageStatsPlugin { ok -> finished.complete(ok) })
            engine.plugins.add(SyncPlugin())
            engine.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(loader.findAppBundlePath(), ENTRYPOINT),
            )
            finished.await()
        } finally {
            engine.destroy()
        }
    }

    companion object {
        private const val WORK_NAME = "flowwave-device-usage"
        private const val ENTRYPOINT = "deviceUsageBackgroundMain"
        private const val TIMEOUT_MINUTES = 5L

        /** Keeps an existing schedule, so repeated calls do not postpone the next run. */
        fun schedule(context: Context) {
            val request = PeriodicWorkRequestBuilder<UsageCollectionWorker>(
                3, TimeUnit.HOURS,
                1, TimeUnit.HOURS,
            )
                .setConstraints(Constraints.Builder().setRequiresBatteryNotLow(true).build())
                .build()
            WorkManager.getInstance(context)
                .enqueueUniquePeriodicWork(WORK_NAME, ExistingPeriodicWorkPolicy.KEEP, request)
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
        }
    }
}
