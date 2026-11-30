# Health Connect: testing on a physical device

- Status: Current for roadmap step 8 ([0018](../architecture/0018-health-connect-import.md))
- Last updated: 2026-11-30

The automated tests replace Health Connect with a fake
(`apps/mobile/test/support/fake_health_connect.dart`). The Kotlin channel,
Health Connect's own dialogs and real wearable data can only be checked on a
phone. Run this checklist before merging changes to the Health Connect import
and before each release.

## What you need

- An Android phone with Android 9 or later (FlowWave's minimum is API 28).
  Android 14 and later include Health Connect; on Android 9–13 install
  [Health Connect](https://play.google.com/store/apps/details?id=com.google.android.apps.healthdata)
  from Google Play.
- A band paired with **Mi Fitness** (Xiaomi Wear), which writes to Health
  Connect. Wear the band for a few hours and one night before testing, so
  steps, heart rate and sleep exist.
- A computer with the Flutter SDK, `adb` and USB debugging enabled on the
  phone.
- Optional, for the upload checks: the API and PostgreSQL running locally
  (see the [repository README](../../README.md)) and a FlowWave account.

### Zepp Life

Zepp Life, used by some older Mi Band models, does not write to Health Connect
directly. Its only route was through Google Fit, whose APIs Google supports
only until the end of 2026 ([0006](../architecture/0006-health-connect-wearable-gateway.md)).
FlowWave does not support that route. If the band works only with Zepp Life:

1. Check whether the band can be paired with Mi Fitness instead (many models,
   for example the Mi Band 6, can). Unpair it in Zepp Life first.
2. Otherwise, test the import with any other app that writes to Health Connect
   (for example Google Fit's own step counting or a test app), and use manual
   sleep entry in FlowWave (Today → Sleep).

## Prepare the data

1. In Mi Fitness, open **Profile** and find **Health Connect** (in some
   versions under third-party data access). Connect it and allow Mi Fitness to
   write steps, heart rate, resting heart rate, sleep and exercise.
2. Sync the band in Mi Fitness (pull down on its home screen).
3. In Health Connect, open **Data and access** (Android 14+: Settings →
   Security and privacy → Privacy → Health Connect) and check that steps,
   heart rate and sleep show Mi Fitness as their source. Note one value of
   each type and its time; you compare them with FlowWave later.

## Install FlowWave

```bash
cd apps/mobile
flutter run          # debug build on the connected phone
# with a local API on the computer (the phone reaches it via adb reverse):
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=FLOWWAVE_API_BASE_URL=http://localhost:3000/
```

Complete onboarding, then open **Settings → Health Connect**.

## Checklist

Record each result in the table at the end.

| # | Step | Expected |
| --- | --- | --- |
| 1 | On Android 9–13, uninstall Health Connect and open FlowWave's Health Connect screen. | "Health Connect is not installed"; every data type says it is not available. "Install Health Connect" opens Google Play. Reinstall and return: the screen updates. |
| 2 | Tap **Connect**. | A sheet explains each type and what it is used for. "Continue to Health Connect" opens Health Connect's dialog with steps, heart rate, resting heart rate, sleep and exercise only (no calories, distance, HRV or oxygen saturation). |
| 3 | In the dialog, tap FlowWave's privacy policy link. | FlowWave's "Health Connect and your privacy" screen opens. Back returns to the dialog. |
| 4 | Allow every type except heart rate. | "Connected. The first import has run." Status "Connected" with a last successful sync time. Heart rate says "Not allowed in FlowWave"; the others show the latest day and `com.xiaomi.wearable` (Mi Fitness, or the package of your app) as source, or "no data in the imported period". |
| 5 | Compare with the values noted in Health Connect. | Each hour's steps match Health Connect's hourly total. Nights match their start and end in local time. Hours without data are not shown as zero anywhere. |
| 6 | Open **Diagnostics** (top right). | Status, features, permissions and, per type, token stored yes/no, times, error codes and counts. No step counts, heart rates, sleep times, tokens or record IDs. |
| 7 | Walk a few hundred steps, sync Mi Fitness, then tap **Sync now**. | "N changes imported." Only the changed hours change. Tap again: "Up to date." |
| 8 | In Health Connect, delete one sleep session written by Mi Fitness, then tap **Sync now**. | The night disappears from FlowWave (signed out: at once; signed in: once the server confirms the deletion). |
| 9 | In Health Connect → App permissions → FlowWave, switch off **Sleep**. Return to FlowWave and tap **Sync now**. | "Switched off in Health Connect, no longer read: Sleep and sleep stages". Sleep then says "Not allowed in FlowWave". Already imported nights stay. |
| 10 | If a second app writes steps (for example the phone's own step counter through Google Fit), set the app priority in Health Connect (Data and access → Steps → Data sources and priority) and tap **Sync now**. | Steps per hour equal the priority app's count, not the sum of both. The metric lists both packages as sources. |
| 11 | Tap **Import older history (up to 90 days)** (only shown when the phone's Health Connect supports it). | Health Connect asks for the history permission. Allowed: "Older history imported." and older days appear. Refused: "Older history was not allowed in Health Connect." |
| 12 | Change the phone's time zone (Settings → System → Date and time), record a short exercise in Mi Fitness, sync, then **Sync now**. Change the zone back. | The new exercise keeps the local time it was recorded at; older records keep theirs. |
| 13 | Turn on airplane mode, tap **Sync now**. | The import still works (it is local). Signed in, the upload waits; after turning the network on it is sent and Diagnostics shows nothing waiting. |
| 14 | Leave FlowWave for at least 15 minutes, add data in Mi Fitness, return to FlowWave. | The import runs on return; the last successful sync time updates without tapping anything. |
| 15 | Diagnostics → **Read everything again**. | "Up to date." when nothing changed in Health Connect; signed in, nothing is uploaded again. |
| 16 | Today → **Sleep** → **Save**. | Two taps save last night (23:00–07:00 the first time, then the last entry's times); the Timeline shows it. |
| 17 | **Disconnect**, tick "Also delete the imported data", confirm. | "Disconnected and imported data deleted." Status "Not connected". FlowWave no longer appears with permissions in Health Connect. Signed in, the server's Health Connect data for the account is deleted. |

### Logs

While running the checklist, keep the app's log and check it afterwards:

```bash
adb logcat -c
# ... run the checklist ...
adb logcat -d > /tmp/flowwave-logcat.txt
grep -iE "bpm|heart|steps|sleep|token" /tmp/flowwave-logcat.txt | grep -i flowwave
```

The log may contain error codes (for example `rate_limited`) and counts, but
never values, changes tokens, record IDs or package lists. Report anything else
as a privacy bug.

### Signed in (optional)

With a local API and an account, after step 7 check the server:

```bash
psql "$DATABASE_URL" -c "SELECT metric, count(*) FROM health_samples GROUP BY metric;"
psql "$DATABASE_URL" -c "SELECT source_key, provider_package FROM health_data_sources;"
```

Expected: `steps` and `resting_heart_rate` rows, `health_connect:aggregate`
and `health_connect:<package>` sources, and no `heart_rate` rows while heart
rate is not allowed.

## Results

| Date | Phone and Android version | Health Connect version | Band and app | Steps passed | Notes |
| --- | --- | --- | --- | --- | --- |
| | | | | | |
