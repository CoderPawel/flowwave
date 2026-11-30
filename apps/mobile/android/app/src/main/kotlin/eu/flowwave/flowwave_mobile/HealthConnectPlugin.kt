package eu.flowwave.flowwave_mobile

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.HealthConnectFeatures
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.changes.DeletionChange
import androidx.health.connect.client.changes.UpsertionChange
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.Record
import androidx.health.connect.client.records.RestingHeartRateRecord
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.request.AggregateGroupByDurationRequest
import androidx.health.connect.client.request.ChangesTokenRequest
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.time.Duration
import java.time.Instant
import kotlin.reflect.KClass
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/**
 * The minimal Health Connect bridge of decision 0018. Read-only: it never
 * writes to Health Connect. It returns only the fields FlowWave stores
 * (record IDs, data origins, times, offsets and the listed values); titles,
 * notes, routes and devices are never read. Errors carry a stable code and
 * no message, so nothing from a record can reach a log.
 */
class HealthConnectPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener,
    PluginRegistry.NewIntentListener {

    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private var activityBinding: ActivityPluginBinding? = null
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingLaunchAction: String? = null
    private val permissionContract = PermissionController.createRequestPermissionResultContract()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addActivityResultListener(this)
        binding.addOnNewIntentListener(this)
        pendingLaunchAction = launchActionOf(binding.activity.intent)
    }

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addActivityResultListener(this)
        binding.addOnNewIntentListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding?.removeOnNewIntentListener(this)
        activityBinding = null
    }

    override fun onNewIntent(intent: Intent): Boolean {
        val action = launchActionOf(intent) ?: return false
        channel.invokeMethod("launchAction", action)
        return true
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PERMISSION_REQUEST_CODE) return false
        val result = pendingPermissionResult ?: return true
        pendingPermissionResult = null
        val granted = permissionContract.parseResult(resultCode, data)
        result.success(granted.toList())
        return true
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getSdkStatus" -> result.success(sdkStatus())
            "takeLaunchAction" -> {
                result.success(pendingLaunchAction)
                pendingLaunchAction = null
            }
            "openInstallOrUpdate" -> result.success(openStore())
            "openSettings" -> result.success(openSettings())
            "requestPermissions" -> requestPermissions(call, result)
            else -> withClient(result) { client -> handleClientCall(client, call) }
        }
    }

    private suspend fun handleClientCall(client: HealthConnectClient, call: MethodCall): Any? =
        when (call.method) {
            "getFeatureStatus" -> mapOf(
                "backgroundRead" to featureAvailable(client, HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_IN_BACKGROUND),
                "historyRead" to featureAvailable(client, HealthConnectFeatures.FEATURE_READ_HEALTH_DATA_HISTORY),
            )
            "getGrantedPermissions" -> client.permissionController.getGrantedPermissions().toList()
            "revokeAllPermissions" -> {
                client.permissionController.revokeAllPermissions()
                null
            }
            "getChangesToken" -> client.getChangesToken(
                ChangesTokenRequest(recordTypes = setOf(recordClass(call.argument<String>("type")))),
            )
            "getChanges" -> changes(client, call.argument<String>("token") ?: throw IllegalArgumentException())
            "readRecords" -> readRecords(client, call)
            "aggregate" -> aggregate(client, call)
            else -> throw UnsupportedOperationException()
        }

    private fun withClient(result: MethodChannel.Result, block: suspend (HealthConnectClient) -> Any?) {
        if (sdkStatus() != "available") {
            result.error("unavailable", null, null)
            return
        }
        val client = HealthConnectClient.getOrCreate(context)
        scope.launch {
            try {
                result.success(block(client))
            } catch (error: Throwable) {
                result.error(errorCode(error), null, null)
            }
        }
    }

    private fun sdkStatus(): String =
        when (HealthConnectClient.getSdkStatus(context, PROVIDER_PACKAGE)) {
            HealthConnectClient.SDK_AVAILABLE -> "available"
            HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED -> "update_required"
            else -> "not_installed"
        }

    private fun featureAvailable(client: HealthConnectClient, feature: Int): Boolean =
        client.features.getFeatureStatus(feature) == HealthConnectFeatures.FEATURE_STATUS_AVAILABLE

    private fun requestPermissions(call: MethodCall, result: MethodChannel.Result) {
        val activity: Activity = activityBinding?.activity ?: run {
            result.error("no_activity", null, null)
            return
        }
        if (pendingPermissionResult != null) {
            result.error("request_in_progress", null, null)
            return
        }
        val permissions = call.argument<List<String>>("permissions")?.toSet().orEmpty()
        if (permissions.isEmpty() || !permissions.all { it in READ_PERMISSIONS }) {
            result.error("invalid_argument", null, null)
            return
        }
        pendingPermissionResult = result
        try {
            activity.startActivityForResult(permissionContract.createIntent(activity, permissions), PERMISSION_REQUEST_CODE)
        } catch (error: ActivityNotFoundException) {
            pendingPermissionResult = null
            result.error("unavailable", null, null)
        }
    }

    private fun openStore(): Boolean {
        val uri = Uri.parse("market://details?id=$PROVIDER_PACKAGE&url=healthconnect%3A%2F%2Fonboarding")
        val intent = Intent(Intent.ACTION_VIEW, uri).setPackage("com.android.vending").putExtra("overlay", true)
            .putExtra("callerId", context.packageName).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return start(intent) ||
            start(Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=$PROVIDER_PACKAGE")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    private fun openSettings(): Boolean =
        start(HealthConnectClient.getHealthConnectManageDataIntent(context, PROVIDER_PACKAGE).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))

    private fun start(intent: Intent): Boolean =
        try {
            (activityBinding?.activity ?: context).startActivity(intent)
            true
        } catch (error: ActivityNotFoundException) {
            false
        }

    private suspend fun changes(client: HealthConnectClient, token: String): Map<String, Any?> {
        val response = client.getChanges(token)
        return mapOf(
            "changes" to response.changes.mapNotNull { change ->
                when (change) {
                    is UpsertionChange -> recordMap(change.record)?.let { mapOf("upsert" to it) }
                    is DeletionChange -> mapOf("deletedId" to change.recordId)
                    else -> null
                }
            },
            "nextToken" to response.nextChangesToken,
            "hasMore" to response.hasMore,
            "tokenExpired" to response.changesTokenExpired,
        )
    }

    private suspend fun readRecords(client: HealthConnectClient, call: MethodCall): Map<String, Any?> {
        val type = recordClass(call.argument<String>("type"))
        val request = ReadRecordsRequest(
            recordType = type,
            timeRangeFilter = timeRange(call),
            pageSize = PAGE_SIZE,
            pageToken = call.argument<String>("pageToken"),
        )
        val response = client.readRecords(request)
        return mapOf(
            "records" to response.records.mapNotNull { recordMap(it) },
            "nextPageToken" to response.pageToken,
        )
    }

    private suspend fun aggregate(client: HealthConnectClient, call: MethodCall): List<Map<String, Any?>> {
        val metric = call.argument<String>("metric")
        val bucketMinutes = call.argument<Int>("bucketMinutes") ?: throw IllegalArgumentException()
        val metrics = when (metric) {
            "steps" -> setOf(StepsRecord.COUNT_TOTAL)
            "heart_rate" -> setOf(HeartRateRecord.BPM_MIN, HeartRateRecord.BPM_AVG, HeartRateRecord.BPM_MAX, HeartRateRecord.MEASUREMENTS_COUNT)
            else -> throw IllegalArgumentException()
        }
        val groups = client.aggregateGroupByDuration(
            AggregateGroupByDurationRequest(metrics, timeRange(call), Duration.ofMinutes(bucketMinutes.toLong())),
        )
        return groups.map { group ->
            val result = group.result
            mapOf(
                "startMs" to group.startTime.toEpochMilli(),
                "endMs" to group.endTime.toEpochMilli(),
                "offsetSeconds" to group.zoneOffset.totalSeconds,
                "dataOrigins" to result.dataOrigins.map { it.packageName },
                "count" to result[StepsRecord.COUNT_TOTAL],
                "minBpm" to result[HeartRateRecord.BPM_MIN],
                "avgBpm" to result[HeartRateRecord.BPM_AVG],
                "maxBpm" to result[HeartRateRecord.BPM_MAX],
                "sampleCount" to result[HeartRateRecord.MEASUREMENTS_COUNT],
            )
        }
    }

    private fun timeRange(call: MethodCall): TimeRangeFilter {
        val start = call.argument<Number>("startMs")?.toLong() ?: throw IllegalArgumentException()
        val end = call.argument<Number>("endMs")?.toLong() ?: throw IllegalArgumentException()
        return TimeRangeFilter.between(Instant.ofEpochMilli(start), Instant.ofEpochMilli(end))
    }

    /** Only the fields of decision 0018. Steps and heart rate return their time window; values come from aggregates. */
    private fun recordMap(record: Record): Map<String, Any?>? {
        val identity = mapOf(
            "id" to record.metadata.id,
            "origin" to record.metadata.dataOrigin.packageName,
            "lastModifiedMs" to record.metadata.lastModifiedTime.toEpochMilli(),
        )
        return when (record) {
            is StepsRecord -> identity + mapOf("type" to "steps", "startMs" to record.startTime.toEpochMilli(), "endMs" to record.endTime.toEpochMilli())
            is HeartRateRecord -> identity + mapOf("type" to "heart_rate", "startMs" to record.startTime.toEpochMilli(), "endMs" to record.endTime.toEpochMilli())
            is RestingHeartRateRecord -> identity + mapOf(
                "type" to "resting_heart_rate",
                "timeMs" to record.time.toEpochMilli(),
                "offsetSeconds" to record.zoneOffset?.totalSeconds,
                "bpm" to record.beatsPerMinute,
            )
            is SleepSessionRecord -> identity + mapOf(
                "type" to "sleep",
                "startMs" to record.startTime.toEpochMilli(),
                "endMs" to record.endTime.toEpochMilli(),
                "startOffsetSeconds" to record.startZoneOffset?.totalSeconds,
                "endOffsetSeconds" to record.endZoneOffset?.totalSeconds,
                "stages" to record.stages.map {
                    mapOf("startMs" to it.startTime.toEpochMilli(), "endMs" to it.endTime.toEpochMilli(), "stage" to it.stage)
                },
            )
            is ExerciseSessionRecord -> identity + mapOf(
                "type" to "exercise",
                "startMs" to record.startTime.toEpochMilli(),
                "endMs" to record.endTime.toEpochMilli(),
                "startOffsetSeconds" to record.startZoneOffset?.totalSeconds,
                "endOffsetSeconds" to record.endZoneOffset?.totalSeconds,
                "exerciseType" to record.exerciseType,
            )
            else -> null
        }
    }

    private fun recordClass(type: String?): KClass<out Record> =
        RECORD_TYPES[type] ?: throw IllegalArgumentException()

    private fun launchActionOf(intent: Intent?): String? =
        when (intent?.action) {
            "androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE", "android.intent.action.VIEW_PERMISSION_USAGE" -> "show_permissions_rationale"
            else -> null
        }

    private fun errorCode(error: Throwable): String =
        when (error) {
            is SecurityException -> "permission_denied"
            is IllegalArgumentException, is UnsupportedOperationException -> "invalid_argument"
            else -> if (error.message?.contains("rate limit", ignoreCase = true) == true) "rate_limited" else "unavailable"
        }

    companion object {
        const val CHANNEL = "eu.flowwave/health_connect"
        private const val PROVIDER_PACKAGE = "com.google.android.apps.healthdata"
        private const val PERMISSION_REQUEST_CODE = 0x4843
        private const val PAGE_SIZE = 1000

        private val RECORD_TYPES: Map<String, KClass<out Record>> = mapOf(
            "steps" to StepsRecord::class,
            "heart_rate" to HeartRateRecord::class,
            "resting_heart_rate" to RestingHeartRateRecord::class,
            "sleep" to SleepSessionRecord::class,
            "exercise" to ExerciseSessionRecord::class,
        )

        /** Must match the permissions declared in AndroidManifest.xml. */
        private val READ_PERMISSIONS: Set<String> =
            RECORD_TYPES.values.map { HealthPermission.getReadPermission(it) }.toSet() +
                HealthPermission.PERMISSION_READ_HEALTH_DATA_HISTORY
    }
}
