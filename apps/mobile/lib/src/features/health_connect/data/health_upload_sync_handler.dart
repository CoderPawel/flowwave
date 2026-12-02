import 'dart:convert';

import '../../../core/errors/app_failure.dart';
import '../../../core/ids.dart';
import '../../../core/sync/outbox_operation.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../core/sync/sync_category.dart';
import '../../../core/sync/sync_config.dart';
import '../../../core/sync/sync_service.dart';
import '../../consent/domain/consent_catalog.dart';
import '../../consent/domain/consent_repository.dart';
import '../../consent/domain/consent_status.dart';
import '../domain/health_import_rules.dart';
import '../domain/health_import_service.dart';
import '../domain/health_record.dart';
import '../domain/health_store.dart';
import 'dio_health_import_remote_data_source.dart';

/// Outbox kind of the Health Connect upload, sent to `POST /v1/health-imports`.
const String healthUploadOperationKind = 'health_upload';

/// The one queued upload operation. Its payload only marks the import run
/// that queued it: the rows themselves wait in `health_records`.
const String healthUploadOperationId = 'health-upload';

/// Upload passes per send, so a phone with a long history cannot loop
/// forever (40,000 rows).
const int _maxBatchesPerSend = 200;

/// Uploads waiting Health Connect rows in batches (decision 0018). Each
/// record has its own result, so one invalid record does not block the
/// others; refused records are marked and not sent again until they change.
/// The consent is checked before every batch, so a withdrawal during an
/// upload stops it (decision 0021).
class HealthUploadSyncHandler
    implements SyncHandler, SyncParticipant, HealthUploadQueue {
  HealthUploadSyncHandler({
    required this._store,
    required this._remote,
    required this._outbox,
    required this._consent,
    required this._isSyncEnabled,
    SyncConfig? config,
    DateTime Function()? now,
  }) : _config = config ?? SyncConfig(),
       _now = now ?? (() => DateTime.now().toUtc());

  final HealthStore _store;
  final HealthImportRemoteDataSource _remote;
  final OutboxRepository _outbox;
  final ConsentRepository _consent;
  final bool Function() _isSyncEnabled;
  final SyncConfig _config;
  final DateTime Function() _now;

  @override
  String get kind => healthUploadOperationKind;

  @override
  SyncCategory get category => SyncCategory.healthData;

  Future<bool> _consentGranted() async => consentState(
    await _consent.log(),
    ConsentType.healthData,
    sourceId: healthConnectSourceId,
  ).isGranted;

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
        id: healthUploadOperationId,
        kind: healthUploadOperationKind,
        payload: jsonEncode({'importRun': newUuid()}),
        createdAt: now,
        nextAttemptAt: now,
      ),
    );
  }

  @override
  Future<void> prepareForSync() => schedule();

  @override
  Future<void> send(OutboxOperation operation) async {
    final limit = _config.batchSizeFor(HealthImportLimits.maxRecords);
    for (var pass = 0; pass < _maxBatchesPerSend; pass++) {
      // Without consent the server refuses every record; they wait until
      // the user allows Health Connect again, or are deleted with the
      // withdrawal.
      if (!await _consentGranted()) return;
      final rows = await _store.pendingUpload(limit: limit);
      if (rows.isEmpty) return;
      final now = _now();
      final valid = [
        for (final row in rows)
          if (_isValid(row.toUploadJson(), row.sourceKey, now)) row,
      ];
      for (final row in rows) {
        if (!valid.contains(row)) {
          await _store.markRejected(row.key, row.version, 'validation_failed');
        }
      }
      if (valid.isEmpty) continue;
      final batch = takeWithinBytes(valid, _body);
      final List<HealthImportResult> results;
      try {
        results = await _remote.upload(_body(batch));
      } on ConsentRequiredFailure {
        return;
      }
      if (results.length != batch.length) throw const AppFailure.unknown();
      var consentMissing = false;
      await _store.transaction(() async {
        for (final (index, row) in batch.indexed) {
          final result = results[index];
          if (result.code == 'consent_required') {
            // Stays pending: sent once the consent is given again.
            consentMissing = true;
          } else if (result.isRejected) {
            await _store.markRejected(
              row.key,
              row.version,
              result.code ?? 'rejected',
            );
          } else {
            await _store.markUploaded(row.key, row.version);
          }
        }
      });
      if (consentMissing) return;
    }
  }

  static Map<String, Object?> _body(List<HealthRecord> rows) {
    final sources = <String, String?>{
      for (final row in rows) row.sourceKey: row.providerPackage,
    };
    return {
      'sources': [
        for (final MapEntry(:key, :value) in sources.entries)
          {'sourceKey': key, 'providerPackage': value},
      ],
      'records': [for (final row in rows) row.toUploadJson()],
    };
  }

  static bool _isValid(
    Map<String, Object?> json,
    String sourceKey,
    DateTime now,
  ) {
    try {
      validateHealthImportRecord(json, {sourceKey}, now);
      return true;
    } on HealthRecordViolation {
      return false;
    }
  }

  @override
  Future<void> markSent(OutboxOperation operation) async {}
}
