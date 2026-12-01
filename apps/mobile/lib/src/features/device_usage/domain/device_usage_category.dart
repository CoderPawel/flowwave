/// Broad app categories (decision 0019). The names are the wire names of
/// `DEVICE_USAGE_CATEGORIES` in `@flowwave/core`; a test compares both with
/// `packages/core/test-vectors/device-usage.json`.
enum DeviceUsageCategory {
  work,
  communication,
  social,
  video,
  games,
  browser,
  productivity,
  health,
  navigation,
  other;

  String get wireName => name;
}

/// Packages of the system UI: notification shade, quick settings and the
/// recent apps screen on some phones. Not apps: their time is screen time
/// in no category, and they never count as an app switch.
const Set<String> systemUiPackages = {'com.android.systemui'};

/// What the phone knows about the packages of one batch of events. Package
/// names live only in memory while the batch is aggregated.
class UsagePackageContext {
  const UsagePackageContext({
    this.ownPackage,
    this.launcherPackages = const {},
    this.declaredCategories = const {},
  });

  /// FlowWave's own package, which counts as `health`.
  final String? ownPackage;

  /// Home screen apps found with the launcher intent.
  final Set<String> launcherPackages;

  /// The category an app declares to Android (`game`, `video`, `social`,
  /// `maps` or `productivity`), for packages the tables do not know.
  final Map<String, String> declaredCategories;
}

/// The category of [package], or `null` when it is not an app the user
/// works in: the launcher or the system UI. Order: FlowWave itself, the
/// exact table, the prefixes, the category the app declares, then `other`.
DeviceUsageCategory? categorizePackage(
  String package,
  UsagePackageContext context,
) {
  if (systemUiPackages.contains(package) ||
      context.launcherPackages.contains(package)) {
    return null;
  }
  if (package == context.ownPackage) return DeviceUsageCategory.health;
  final known = packageCategories[package];
  if (known != null) return known;
  for (final MapEntry(key: prefix, value: category)
      in packagePrefixCategories.entries) {
    if (package.startsWith(prefix)) return category;
  }
  final declared =
      declaredAndroidCategories[context.declaredCategories[package]];
  return declared ?? DeviceUsageCategory.other;
}

/// Whether the tables decide [package] without asking Android.
bool isCategorizedByTable(String package) =>
    systemUiPackages.contains(package) ||
    packageCategories.containsKey(package) ||
    packagePrefixCategories.keys.any(package.startsWith);

/// `ApplicationInfo.category` names the channel returns, and what they mean
/// here. Audio, image, news and accessibility apps stay `other`.
const Map<String, DeviceUsageCategory> declaredAndroidCategories = {
  'game': DeviceUsageCategory.games,
  'video': DeviceUsageCategory.video,
  'social': DeviceUsageCategory.social,
  'maps': DeviceUsageCategory.navigation,
  'productivity': DeviceUsageCategory.productivity,
};

/// Package prefixes of app families. Checked in order after the exact table.
const Map<String, DeviceUsageCategory> packagePrefixCategories = {
  'com.microsoft.office.': DeviceUsageCategory.work,
  'com.google.android.apps.docs': DeviceUsageCategory.work,
  'com.atlassian.': DeviceUsageCategory.work,
  'org.mozilla.': DeviceUsageCategory.browser,
  'com.opera.': DeviceUsageCategory.browser,
  'com.king.': DeviceUsageCategory.games,
  'com.supercell.': DeviceUsageCategory.games,
  'com.gameloft.': DeviceUsageCategory.games,
  'com.rovio.': DeviceUsageCategory.games,
};

/// Common apps by exact package. Versioned with the app, never downloaded;
/// unknown apps fall back to their declared category or `other`.
const Map<String, DeviceUsageCategory> packageCategories = {
  // Work: mail, office suites, remote meetings, work chat.
  'com.google.android.gm': DeviceUsageCategory.work,
  'com.microsoft.teams': DeviceUsageCategory.work,
  'com.microsoft.skydrive': DeviceUsageCategory.work,
  'com.Slack': DeviceUsageCategory.work,
  'us.zoom.videomeetings': DeviceUsageCategory.work,
  'com.cisco.webex.meetings': DeviceUsageCategory.work,
  'com.github.android': DeviceUsageCategory.work,
  'com.google.android.apps.meetings': DeviceUsageCategory.work,
  // Communication: messages, calls, contacts. Content is never read.
  'com.whatsapp': DeviceUsageCategory.communication,
  'com.whatsapp.w4b': DeviceUsageCategory.communication,
  'org.telegram.messenger': DeviceUsageCategory.communication,
  'org.thoughtcrime.securesms': DeviceUsageCategory.communication,
  'com.facebook.orca': DeviceUsageCategory.communication,
  'com.google.android.apps.messaging': DeviceUsageCategory.communication,
  'com.android.mms': DeviceUsageCategory.communication,
  'com.samsung.android.messaging': DeviceUsageCategory.communication,
  'com.google.android.dialer': DeviceUsageCategory.communication,
  'com.android.dialer': DeviceUsageCategory.communication,
  'com.samsung.android.dialer': DeviceUsageCategory.communication,
  'com.android.contacts': DeviceUsageCategory.communication,
  'com.google.android.contacts': DeviceUsageCategory.communication,
  'com.google.android.apps.tachyon': DeviceUsageCategory.communication,
  'com.discord': DeviceUsageCategory.communication,
  'com.viber.voip': DeviceUsageCategory.communication,
  'com.skype.raider': DeviceUsageCategory.communication,
  'jp.naver.line.android': DeviceUsageCategory.communication,
  'com.tencent.mm': DeviceUsageCategory.communication,
  // Social.
  'com.instagram.android': DeviceUsageCategory.social,
  'com.instagram.barcelona': DeviceUsageCategory.social,
  'com.facebook.katana': DeviceUsageCategory.social,
  'com.facebook.lite': DeviceUsageCategory.social,
  'com.twitter.android': DeviceUsageCategory.social,
  'com.zhiliaoapp.musically': DeviceUsageCategory.social,
  'com.ss.android.ugc.trill': DeviceUsageCategory.social,
  'com.snapchat.android': DeviceUsageCategory.social,
  'com.reddit.frontpage': DeviceUsageCategory.social,
  'com.pinterest': DeviceUsageCategory.social,
  'com.linkedin.android': DeviceUsageCategory.social,
  'com.tumblr': DeviceUsageCategory.social,
  'org.joinmastodon.android': DeviceUsageCategory.social,
  'xyz.blueskyweb.app': DeviceUsageCategory.social,
  // Video and streaming.
  'com.google.android.youtube': DeviceUsageCategory.video,
  'com.google.android.apps.youtube.kids': DeviceUsageCategory.video,
  'com.netflix.mediaclient': DeviceUsageCategory.video,
  'com.amazon.avod.thirdpartyclient': DeviceUsageCategory.video,
  'com.disney.disneyplus': DeviceUsageCategory.video,
  'com.wbd.stream': DeviceUsageCategory.video,
  'tv.twitch.android.app': DeviceUsageCategory.video,
  'pl.tvn.player': DeviceUsageCategory.video,
  'org.videolan.vlc': DeviceUsageCategory.video,
  // Browsers. Pages and addresses are never read.
  'com.android.chrome': DeviceUsageCategory.browser,
  'com.chrome.beta': DeviceUsageCategory.browser,
  'com.brave.browser': DeviceUsageCategory.browser,
  'com.microsoft.emmx': DeviceUsageCategory.browser,
  'com.sec.android.app.sbrowser': DeviceUsageCategory.browser,
  'com.duckduckgo.mobile.android': DeviceUsageCategory.browser,
  'com.vivaldi.browser': DeviceUsageCategory.browser,
  'com.mi.globalbrowser': DeviceUsageCategory.browser,
  'com.android.browser': DeviceUsageCategory.browser,
  'com.kiwibrowser.browser': DeviceUsageCategory.browser,
  'com.google.android.googlequicksearchbox': DeviceUsageCategory.browser,
  // Productivity: notes, tasks, calendar, reading.
  'com.google.android.keep': DeviceUsageCategory.productivity,
  'com.google.android.calendar': DeviceUsageCategory.productivity,
  'com.google.android.apps.tasks': DeviceUsageCategory.productivity,
  'com.samsung.android.calendar': DeviceUsageCategory.productivity,
  'com.android.calendar': DeviceUsageCategory.productivity,
  'com.xiaomi.calendar': DeviceUsageCategory.productivity,
  'com.miui.notes': DeviceUsageCategory.productivity,
  'com.todoist': DeviceUsageCategory.productivity,
  'com.ticktick.task': DeviceUsageCategory.productivity,
  'com.microsoft.todos': DeviceUsageCategory.productivity,
  'com.evernote': DeviceUsageCategory.productivity,
  'notion.id': DeviceUsageCategory.productivity,
  'md.obsidian': DeviceUsageCategory.productivity,
  'com.anydo': DeviceUsageCategory.productivity,
  'com.amazon.kindle': DeviceUsageCategory.productivity,
  'com.google.android.apps.books': DeviceUsageCategory.productivity,
  // Health, fitness and wellbeing.
  'com.xiaomi.wearable': DeviceUsageCategory.health,
  'com.mi.health': DeviceUsageCategory.health,
  'com.xiaomi.hm.health': DeviceUsageCategory.health,
  'com.google.android.apps.fitness': DeviceUsageCategory.health,
  'com.google.android.apps.healthdata': DeviceUsageCategory.health,
  'com.sec.android.app.shealth': DeviceUsageCategory.health,
  'com.huawei.health': DeviceUsageCategory.health,
  'com.fitbit.FitbitMobile': DeviceUsageCategory.health,
  'com.garmin.android.apps.connectmobile': DeviceUsageCategory.health,
  'com.strava': DeviceUsageCategory.health,
  'com.calm.android': DeviceUsageCategory.health,
  'com.getsomeheadspace.android': DeviceUsageCategory.health,
  'com.northcube.sleepcycle': DeviceUsageCategory.health,
  // Navigation and transport. Locations are never read.
  'com.google.android.apps.maps': DeviceUsageCategory.navigation,
  'com.waze': DeviceUsageCategory.navigation,
  'com.here.app.maps': DeviceUsageCategory.navigation,
  'net.osmand': DeviceUsageCategory.navigation,
  'net.osmand.plus': DeviceUsageCategory.navigation,
  'com.sygic.aura': DeviceUsageCategory.navigation,
  'com.ubercab': DeviceUsageCategory.navigation,
  'ee.mtakso.client': DeviceUsageCategory.navigation,
  'com.citynav.jakdojade.pl.android': DeviceUsageCategory.navigation,
  'de.hafas.android.db': DeviceUsageCategory.navigation,
  // Games without a declared category.
  'com.mojang.minecraftpe': DeviceUsageCategory.games,
};
