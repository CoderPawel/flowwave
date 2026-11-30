import 'life_event.dart';

/// Lifestyle events on this phone, the source of truth (decision 0017).
/// Every write saves the row and, while sync is on, its upload in one
/// transaction. Writes throw [LifeEventRuleViolation] for invalid values.
abstract interface class LifeEventRepository {
  /// Events that started in [[fromUtc], [toUtc]), newest first, with a
  /// focus session that is still running even if it started earlier and
  /// sleep that ended in the range.
  /// Deleted events are left out.
  Stream<List<LifeEvent>> watchDay(DateTime fromUtc, DateTime toUtc);

  /// The focus session that is running, if any.
  Stream<LifeEvent?> watchRunningFocus();

  /// Up to [limit] of the most recently logged distinct choices, newest
  /// first, to repeat in one tap. Focus sessions have their own button.
  Stream<List<QuickChoice>> watchRecentChoices({int limit = 4});

  Future<LifeEvent?> find(String id);

  /// Logs [choice] now. Exercise and rest end now and start their duration
  /// earlier.
  Future<LifeEvent> log(QuickChoice choice);

  /// Saves a new event entered in the editor, such as last night's sleep.
  Future<LifeEvent> create(LifeEventDetails details);

  /// The most recent event of [type] that is not deleted, by start.
  Future<LifeEvent?> latestOfType(LifeEventType type);

  /// Starts a focus session now, or returns the one already running.
  Future<LifeEvent> startFocus();

  /// Stops focus session [id] now.
  Future<LifeEvent> stopFocus(String id);

  /// Saves an edit of event [id]; the type never changes. Returns the event
  /// unchanged when nothing changed.
  Future<LifeEvent> save(String id, LifeEventDetails details);

  /// Deletes event [id] and returns it as it was, for [restore].
  Future<LifeEvent> delete(String id);

  /// Undoes a deletion: saves [previous] again as a newer version.
  Future<LifeEvent> restore(LifeEvent previous);

  /// Queues every event whose latest version the server does not have.
  /// Returns how many operations were added or replaced.
  Future<int> enqueueUnsynced();

  /// Records that the server has [version] of event [id]. A deletion the
  /// server has is removed from the phone.
  Future<void> markSynced(String id, int version);

  Future<void> deleteAll();
}

/// The lifestyle event endpoint of the API.
abstract interface class LifeEventRemoteDataSource {
  /// `PUT /v1/life-events/{id}` with [body]. Safe to repeat.
  Future<void> save(String id, Map<String, Object?> body);
}

/// The event was not found on this phone, for example because it was
/// deleted on another screen.
class LifeEventNotFound implements Exception {
  const LifeEventNotFound(this.id);

  final String id;

  @override
  String toString() => 'LifeEventNotFound($id)';
}
