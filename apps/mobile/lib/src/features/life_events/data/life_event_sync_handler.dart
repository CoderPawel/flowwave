import 'dart:convert';

import '../../../core/sync/outbox_operation.dart';
import '../../../core/sync/sync_service.dart';
import '../domain/life_event_repository.dart';
import 'drift_life_event_repository.dart';

/// Uploads lifestyle events. The server keeps the highest version, so a
/// retried or late upload changes nothing (decision 0017).
class LifeEventSyncHandler implements SyncHandler, SyncParticipant {
  LifeEventSyncHandler({required this._repository, required this._remote});

  final LifeEventRepository _repository;
  final LifeEventRemoteDataSource _remote;

  @override
  String get kind => lifeEventOperationKind;

  @override
  Future<void> send(OutboxOperation operation) =>
      _remote.save(operation.id, _body(operation));

  @override
  Future<void> markSent(OutboxOperation operation) =>
      _repository.markSynced(operation.id, _body(operation)['version']! as int);

  @override
  Future<void> prepareForSync() => _repository.enqueueUnsynced();

  static Map<String, Object?> _body(OutboxOperation operation) =>
      jsonDecode(operation.payload) as Map<String, Object?>;
}
