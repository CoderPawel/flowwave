package eu.flowwave.flowwave_mobile

import android.content.Context
import androidx.work.BackoffPolicy
import androidx.work.Constraints
import androidx.work.CoroutineWorker
import androidx.work.ExistingWorkPolicy
import androidx.work.NetworkType
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkRequest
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
 * The background sync of decision 0021: a one-time job that waits for a
 * connected network and the next due operation. When FlowWave is running the
 * running app syncs and schedules the next job itself; otherwise a headless
 * Flutter engine runs `syncBackgroundMain`, which reports when operations are
 * due next, and the next job is appended after this one. A failed or
 * timed-out run is retried by WorkManager with exponential backoff.
 */
class SyncWorker(
    context: Context,
    params: WorkerParameters,
) : CoroutineWorker(context, params) {

    private data class Outcome(val ok: Boolean, val nextDelayMs: Long?)

    override suspend fun doWork(): Result {
        val outcome = withTimeoutOrNull(TimeUnit.MINUTES.toMillis(TIMEOUT_MINUTES)) {
            withContext(Dispatchers.Main) {
                val running = SyncPlugin.foregroundChannel
                if (running != null) syncInRunningApp(running) else syncHeadless()
            }
        } ?: return Result.retry()
        if (!outcome.ok) return Result.retry()
        outcome.nextDelayMs?.let { schedule(applicationContext, it, append = true) }
        return Result.success()
    }

    private suspend fun syncInRunningApp(channel: MethodChannel) =
        suspendCancellableCoroutine { continuation ->
            channel.invokeMethod(
                "sync",
                null,
                object : MethodChannel.Result {
                    override fun success(result: Any?) = finish(true)
                    override fun error(code: String, message: String?, details: Any?) = finish(false)
                    override fun notImplemented() = finish(false)

                    // The running app schedules the next job after its run.
                    private fun finish(ok: Boolean) {
                        if (continuation.isActive) continuation.resume(Outcome(ok, null))
                    }
                },
            )
        }

    private suspend fun syncHeadless(): Outcome {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(applicationContext)
        loader.ensureInitializationComplete(applicationContext, null)
        val finished = CompletableDeferred<Outcome>()
        val engine = FlutterEngine(applicationContext)
        try {
            engine.plugins.add(SyncPlugin { ok, nextDelayMs -> finished.complete(Outcome(ok, nextDelayMs)) })
            engine.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(loader.findAppBundlePath(), ENTRYPOINT),
            )
            return finished.await()
        } finally {
            engine.destroy()
        }
    }

    companion object {
        private const val WORK_NAME = "flowwave-sync"
        private const val ENTRYPOINT = "syncBackgroundMain"
        private const val TIMEOUT_MINUTES = 8L

        /**
         * Replaces the schedule with one run after [delayMs]. With [append],
         * as called from a running job, the run is chained after the current
         * one instead of cancelling it.
         */
        fun schedule(context: Context, delayMs: Long, append: Boolean) {
            val request = OneTimeWorkRequestBuilder<SyncWorker>()
                .setInitialDelay(delayMs.coerceAtLeast(0L), TimeUnit.MILLISECONDS)
                .setConstraints(
                    Constraints.Builder().setRequiredNetworkType(NetworkType.CONNECTED).build(),
                )
                .setBackoffCriteria(
                    BackoffPolicy.EXPONENTIAL,
                    WorkRequest.MIN_BACKOFF_MILLIS,
                    TimeUnit.MILLISECONDS,
                )
                .build()
            val policy = if (append) ExistingWorkPolicy.APPEND_OR_REPLACE else ExistingWorkPolicy.REPLACE
            WorkManager.getInstance(context).enqueueUniqueWork(WORK_NAME, policy, request)
        }

        fun cancel(context: Context) {
            WorkManager.getInstance(context).cancelUniqueWork(WORK_NAME)
        }
    }
}
