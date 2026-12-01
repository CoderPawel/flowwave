import 'dart:convert';

import '../../../core/errors/app_failure.dart';
import '../../../core/ids.dart';
import '../../../core/sync/outbox_operation.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../core/sync/sync_service.dart';
import '../../consent/domain/consent_catalog.dart';
import '../../consent/domain/consent_repository.dart';
import '../../consent/domain/consent_status.dart';
import '../domain/device_usage_rules.dart';
import '../domain/device_usage_service.dart';
import '../domain/device_usage_store.dart';
import 'dio_device_usage_remote_data_source.dart';

/// Outbox kind of the device usage upload, sent to `POST /v1/device-usage`.
const String deviceUsageUploadOperationKind = 'device_usage_upload';

/// The one queued upload operation. Its payload only marks the run that
/// queued it: the buckets themselves wait in `device_usage_buckets`.
const String deviceUsageUploadOperationId = 'device-usage-upload';

/// Upload passes per send, so a long backlog cannot loop forever.
const int _maxBatchesPerSend = 100;

/// Uploads waiting buckets in batches (decision 0019). Each bucket has its
/// own result; refused buckets are marked and not sent again until they
/// change.
class DeviceUsageUploadSyncHandler
    implements SyncHandler, SyncParticipant, DeviceUsageUploadQueue {
  DeviceUsageUploadSyncHandler({
    required this._store,
    required this._remote,
    required this._outbox,
    required this._consent,
    required this._isSyncEnabled,
    DateTime Function()? now,
  }) : _now = now ?? (() => DateTime.now().toUtc());

  final DeviceUsageStore _store;
  final DeviceUsageRemoteDataSource _remote;
  final OutboxRepository _outbox;
  final ConsentRepository _consent;
  final bool Function() _isSyncEnabled;
  final DateTime Function() _now;

  @override
  String get kind => deviceUsageUploadOperationKind;

  Future<bool> _consentGranted() async =>
      consentState(await _consent.log(), ConsentType.deviceUsage).isGranted;

  @override
  Future<void> schedule() async {
    if (!_isSyncEnabled() ||
        !await _consentGranted() ||
        !await _store.hasPendingUpload()) {
      return;
    }
    final now = _now();
    await _outbox.enqueueOrReplace(
      OutboxOperation(
        id: deviceUsageUploadOperationId,
        kind: deviceUsageUploadOperationKind,
        payload: jsonEncode({'run': newUuid()}),
        createdAt: now,
        nextAttemptAt: now,
      ),
    );
  }

  @override
  Future<void> prepareForSync() => schedule();

  @override
  Future<void> send(OutboxOperation operation) async {
    // Without consent the server refuses every bucket; they wait until the
    // user allows device usage again, or are deleted with the withdrawal.
    if (!await _consentGranted()) return;
    for (var pass = 0; pass < _maxBatchesPerSend; pass++) {
      final buckets = await _store.pendingUpload(
        limit: DeviceUsageLimits.maxBuckets,
      );
      if (buckets.isEmpty) return;
      final now = _now();
      final valid = [
        for (final bucket in buckets)
          if (_isValid(bucket.toUploadJson(), now)) bucket,
      ];
      for (final bucket in buckets) {
        if (!valid.contains(bucket)) {
          await _store.markRejected(
            bucket.startUtc,
            bucket.version,
            'validation_failed',
          );
        }
      }
      if (valid.isEmpty) continue;
      final results = await _remote.upload([
        for (final bucket in valid) bucket.toUploadJson(),
      ]);
      if (results.length != valid.length) throw const AppFailure.unknown();
      await _store.transaction(() async {
        for (final (index, bucket) in valid.indexed) {
          final result = results[index];
          if (result.isRejected) {
            await _store.markRejected(
              bucket.startUtc,
              bucket.version,
              result.code ?? 'rejected',
            );
          } else {
            await _store.markUploaded(bucket.startUtc, bucket.version);
          }
        }
      });
    }
  }

  static bool _isValid(Map<String, Object?> json, DateTime now) {
    try {
      validateDeviceUsageBucket(json, now);
      return true;
    } on DeviceUsageViolation {
      return false;
    }
  }

  @override
  Future<void> markSent(OutboxOperation operation) async {}
}
