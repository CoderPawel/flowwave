import 'dart:convert';

import '../../../core/sync/outbox_operation.dart';
import '../../../core/sync/sync_category.dart';
import '../../../core/sync/sync_service.dart';
import '../domain/check_in_repository.dart';
import 'drift_check_in_repository.dart';

/// Uploads check-ins. The server keeps the highest version, so a retried or
/// late upload changes nothing (decision 0016). Sent in batches through
/// `POST /v1/sync/batch` when the API has it (decision 0021).
class CheckInSyncHandler implements BatchableSyncHandler, SyncParticipant {
  CheckInSyncHandler({required this._repository, required this._remote});

  final CheckInRepository _repository;
  final CheckInRemoteDataSource _remote;

  @override
  String get kind => checkInOperationKind;

  @override
  SyncCategory get category => SyncCategory.checkIns;

  @override
  Future<void> send(OutboxOperation operation) =>
      _remote.save(operation.id, _body(operation));

  @override
  Map<String, Object?> batchPayload(OutboxOperation operation) =>
      _body(operation);

  @override
  Future<void> markSent(OutboxOperation operation) =>
      _repository.markSynced(operation.id, _body(operation)['version']! as int);

  @override
  Future<void> prepareForSync() => _repository.enqueueUnsynced();

  static Map<String, Object?> _body(OutboxOperation operation) =>
      jsonDecode(operation.payload) as Map<String, Object?>;
}
