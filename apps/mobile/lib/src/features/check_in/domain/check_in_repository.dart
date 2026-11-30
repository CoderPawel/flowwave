import 'check_in.dart';

/// The result of saving the check-in form.
class CheckInSaveResult {
  const CheckInSaveResult({
    required this.checkIn,
    required this.created,
    required this.changed,
  });

  final CheckIn checkIn;

  /// A new check-in, not an edit.
  final bool created;

  /// `false` when the same values were already saved: nothing was written.
  final bool changed;
}

/// Check-ins on this phone, the source of truth (decision 0016).
abstract interface class CheckInRepository {
  /// The newest check-ins first.
  Stream<List<CheckIn>> watchRecent({int limit = 30});

  Future<CheckIn?> find(String id);

  /// The newest check-in if it can still be edited at [now].
  Future<CheckIn?> latestEditable(DateTime now);

  /// Saves the form for check-in [id]: creates it, or saves a new version
  /// when the values changed. Writes the row and, while sync is on, its
  /// upload in one transaction. Throws [CheckInRuleViolation] for invalid
  /// values and [CheckInEditWindowClosed] for an edit after 15 minutes.
  Future<CheckInSaveResult> save(String id, CheckInValues values);

  /// Queues every check-in whose latest version the server does not have.
  /// Returns how many operations were added or replaced.
  Future<int> enqueueUnsynced();

  /// Records that the server has [version] of check-in [id].
  Future<void> markSynced(String id, int version);

  Future<void> deleteAll();
}

/// The check-in endpoint of the API.
abstract interface class CheckInRemoteDataSource {
  /// `PUT /v1/check-ins/{id}` with [body]. Safe to repeat.
  Future<void> save(String id, Map<String, Object?> body);
}
