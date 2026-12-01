import 'package:flowwave_mobile/src/features/device_usage/domain/device_usage_category.dart';
import 'package:flutter_test/flutter_test.dart';

const context = UsagePackageContext(
  ownPackage: 'eu.flowwave.flowwave_mobile',
  launcherPackages: {'com.miui.home'},
  declaredCategories: {
    'com.example.puzzle': 'game',
    'com.example.cinema': 'video',
    'com.example.friends': 'social',
    'com.example.routes': 'maps',
    'com.example.planner': 'productivity',
    'com.example.radio': 'audio',
    'com.whatsapp': 'social',
  },
);

DeviceUsageCategory? categoryOf(String package) =>
    categorizePackage(package, context);

void main() {
  test('known apps come from the table, before what they declare', () {
    expect(categoryOf('com.whatsapp'), DeviceUsageCategory.communication);
    expect(categoryOf('com.instagram.android'), DeviceUsageCategory.social);
    expect(categoryOf('com.google.android.youtube'), DeviceUsageCategory.video);
    expect(categoryOf('com.android.chrome'), DeviceUsageCategory.browser);
    expect(categoryOf('com.microsoft.teams'), DeviceUsageCategory.work);
    expect(
      categoryOf('com.google.android.keep'),
      DeviceUsageCategory.productivity,
    );
    expect(categoryOf('com.xiaomi.wearable'), DeviceUsageCategory.health);
    expect(
      categoryOf('com.google.android.apps.maps'),
      DeviceUsageCategory.navigation,
    );
    expect(categoryOf('com.mojang.minecraftpe'), DeviceUsageCategory.games);
  });

  test('app families are matched by prefix', () {
    expect(categoryOf('com.microsoft.office.word'), DeviceUsageCategory.work);
    expect(
      categoryOf('com.google.android.apps.docs.editors.sheets'),
      DeviceUsageCategory.work,
    );
    expect(categoryOf('org.mozilla.firefox'), DeviceUsageCategory.browser);
    expect(categoryOf('com.king.candycrushsaga'), DeviceUsageCategory.games);
  });

  test('other apps use the category they declare to Android', () {
    expect(categoryOf('com.example.puzzle'), DeviceUsageCategory.games);
    expect(categoryOf('com.example.cinema'), DeviceUsageCategory.video);
    expect(categoryOf('com.example.friends'), DeviceUsageCategory.social);
    expect(categoryOf('com.example.routes'), DeviceUsageCategory.navigation);
    expect(categoryOf('com.example.planner'), DeviceUsageCategory.productivity);
  });

  test('unknown apps and unused declared categories are other', () {
    expect(categoryOf('com.example.radio'), DeviceUsageCategory.other);
    expect(categoryOf('com.example.unknown'), DeviceUsageCategory.other);
  });

  test('the launcher and the system UI are not apps', () {
    expect(categoryOf('com.miui.home'), isNull);
    expect(categoryOf('com.android.systemui'), isNull);
  });

  test('FlowWave itself counts as health', () {
    expect(
      categoryOf('eu.flowwave.flowwave_mobile'),
      DeviceUsageCategory.health,
    );
  });

  test('only packages the tables do not know are looked up in Android', () {
    expect(isCategorizedByTable('com.whatsapp'), isTrue);
    expect(isCategorizedByTable('com.microsoft.office.excel'), isTrue);
    expect(isCategorizedByTable('com.android.systemui'), isTrue);
    expect(isCategorizedByTable('com.example.puzzle'), isFalse);
  });

  test('the tables only use the ten categories and never other', () {
    final used = {
      ...packageCategories.values,
      ...packagePrefixCategories.values,
      ...declaredAndroidCategories.values,
    };
    expect(used, isNot(contains(DeviceUsageCategory.other)));
    expect(used.difference(DeviceUsageCategory.values.toSet()), isEmpty);
  });
}
