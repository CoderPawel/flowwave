# Phone usage: testing on a physical device

- Status: Current for roadmap step 9 ([0019](../architecture/0019-device-usage-aggregation.md))
- Last updated: 2026-11-30

The automated tests replace Android's usage statistics with a fake
(`apps/mobile/test/support/fake_usage_stats.dart`). The Kotlin channel,
Android's usage access settings, the WorkManager job and real usage events
can only be checked on a phone. Run this checklist before merging changes to
phone usage measurement and before each release.

## What you need

- An Android phone with Android 9 or later (FlowWave's minimum is API 28).
  Some manufacturers (for example Xiaomi with MIUI or HyperOS) also limit
  background work; note the phone's battery settings for FlowWave in the
  results.
- A computer with the Flutter SDK, `adb` and USB debugging enabled on the
  phone.
- Optional, for the upload checks: the API and PostgreSQL running locally
  (see the [repository README](../../README.md)) and a FlowWave account.

## Install FlowWave

```bash
cd apps/mobile
flutter run          # debug build on the connected phone
# with a local API on the computer (the phone reaches it via adb reverse):
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=FLOWWAVE_API_BASE_URL=http://localhost:3000/
```

Complete onboarding, then open **Settings → Phone usage**. Note the time:
measurements start with the next full half hour.

## Checklist

Record each result in the table at the end.

| # | Step | Expected |
| --- | --- | --- |
| 1 | Read the screen before allowing. | It explains what is measured (screen-active time, unlocks, app switches, time per category), what is never collected, how it works and how to stop. Status "Not measured". Nothing is measured yet. |
| 2 | Tap **Allow and open settings**. | Android's usage access settings open on FlowWave's page (on some phones: the list of apps). FlowWave's switch is off. |
| 3 | Without switching it on, return to FlowWave. | Status "Usage access is off", with "Open usage access settings" and "Stop measuring". |
| 4 | Tap **Open usage access settings**, switch FlowWave on, return. | Status "Measuring" and a last measured time, without tapping anything else. |
| 5 | Use a chat app, a browser, YouTube and a game for a few minutes each, going through the home screen between them. Lock and unlock the phone twice. After the next full half hour, tap **Update now**. | "Updated." The number of measured half hours grows. Half hours between allowing in step 2 and step 4 count as not measured. |
| 6 | Tap **Update now** again. | "Updated."; signed in, nothing new is waiting for upload (Data and privacy shows no waiting changes from phone usage). |
| 7 | Switch FlowWave's usage access off in Android settings, wait for the next half hour, return to FlowWave and tap **Update now**. | Status "Usage access is off". The new half hour counts as not measured; earlier measured half hours stay measured. Switch access on again and tap **Update now**: the not measured half hour becomes measured. |
| 8 | Check the background job (below), then leave the phone unused and charged for at least three hours. | The job is listed with the battery-not-low constraint. After three to four hours the last measured time has moved on without opening FlowWave. |
| 9 | Turn on airplane mode and tap **Update now**. | Measuring still works (it is local). Signed in, the upload waits; after turning the network on it is sent. |
| 10 | Change the phone's time zone (Settings → System → Date and time), use an app for a few minutes, wait for the next half hour, tap **Update now**, change the zone back. | Measuring continues. Signed in, the new half hours keep the new zone on the server (see the query below). |
| 11 | Restart the phone and do not open FlowWave for three hours. | The job runs again after the restart (the last measured time moves on). |
| 12 | Data and privacy → switch **Device usage** off. | A dialog asks whether to also delete the data. **Cancel** keeps measuring. Switch off again and confirm without deleting: status "Not measured"; the job is cancelled (below). |
| 13 | Allow again, then **Stop measuring**, tick "Also delete the measured data", confirm. | "Measuring stopped and the data deleted." Status "Not measured". Signed in, the server's usage buckets for the account are deleted. Android's usage access stays on until switched off; **Switch off usage access in Android** is shown only while measuring. |

### Background job

```bash
# Debuggable builds: WorkManager writes its job list to logcat.
adb shell am broadcast -a "androidx.work.diagnostics.REQUEST_DIAGNOSTICS" -p eu.flowwave.flowwave_mobile
adb logcat -d | grep -i "WM-DiagnosticsWrkr"
# Find FlowWave's job and run it now, ignoring its constraints:
adb shell dumpsys jobscheduler | grep -B2 -A10 "eu.flowwave.flowwave_mobile/androidx.work"
adb shell cmd jobscheduler run -f eu.flowwave.flowwave_mobile <job id>
```

Expected: one periodic job (unique name `flowwave-device-usage`) while
measuring and none after stopping. Running it with FlowWave closed updates
the last measured time when FlowWave is opened next; running it with
FlowWave open does the same at once.

### Logs

While running the checklist, keep the app's log and check it afterwards:

```bash
adb logcat -c
# ... run the checklist ...
adb logcat -d > /tmp/flowwave-logcat.txt
grep -iE "com\.|package|usage" /tmp/flowwave-logcat.txt | grep -i flowwave
```

The log may contain WorkManager's own entries, error codes (for example
`read_failed`) and counts, but never package names, app names, window titles
or event lists from FlowWave. Report anything else as a privacy bug.

### Signed in (optional)

With a local API and an account, after step 5 check the server:

```bash
psql "$DATABASE_URL" -c "SELECT bucket_start_utc, time_zone, screen_on_seconds, unlock_count, app_switch_count, communication_seconds, browser_seconds, video_seconds, games_seconds, other_seconds, missing_reason FROM device_usage_buckets ORDER BY bucket_start_utc DESC LIMIT 10;"
```

Expected: one row per half hour since allowing, measured or with a missing
reason, and no column with package or app names. Category seconds never add
up to more than `screen_on_seconds`.

## Results

| Date | Phone and Android version | Battery settings for FlowWave | Steps passed | Notes |
| --- | --- | --- | --- | --- |
| | | | | |
