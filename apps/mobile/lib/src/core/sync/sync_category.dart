/// The data categories whose upload state the data and privacy screen shows
/// (decision 0021). Each sync handler belongs to one.
enum SyncCategory {
  consents('consents'),
  checkIns('check_ins'),
  lifeEvents('life_events'),
  healthData('health_data'),
  deviceUsage('device_usage');

  const SyncCategory(this.storedName);

  /// The value in `sync_category_states.category`.
  final String storedName;

  static SyncCategory? fromStored(String value) {
    for (final category in values) {
      if (category.storedName == value) return category;
    }
    return null;
  }
}
