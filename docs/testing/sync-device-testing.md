# Sync: testing on a physical device

- Status: Current for roadmap step 10 ([0021](../architecture/0021-offline-first-synchronization.md))
- Last updated: 2026-12-02

The automated tests replace the Kotlin sync channel with fakes
(`apps/mobile/test/support/fake_sync_platform.dart`) and the API with a fake
HTTP adapter. Android's network callback, the process-wide locks, the
WorkManager job, the headless Flutter engine and Doze can only be checked on
a phone. Run this checklist before merging changes to synchronization and
before each release.

## What you need

- An Android phone with Android 9 or later (FlowWave's minimum is API 28).
  Some manufacturers (for example Xiaomi with MIUI or HyperOS) also limit
  background work; note the phone's battery settings for FlowWave in the
  results.
- A computer with the Flutter SDK, `adb`, USB debugging enabled on the phone,
  and the API and PostgreSQL running locally (see the
  [repository README](../../README.md)).

## Install FlowWave

Two attempts before dead letter keep the checklist short; the phone reaches
the API through `adb reverse`:

```bash
adb reverse tcp:3000 tcp:3000
cd apps/mobile
flutter run \
  --dart-define=FLOWWAVE_API_BASE_URL=http://localhost:3000/ \
  --dart-define=FLOWWAVE_SYNC_MAX_ATTEMPTS=2
```

Complete onboarding, create an account and open **Settings → Data and
privacy**. Sync status and the state per data category are at the top.

## Checklist

Record each result in the table at the end.

| # | Step | Expected |
| --- | --- | --- |
| 1 | Save a check-in and a lifestyle event. | Every category says "Up to date" with a last upload time; the API log shows one `POST /v1/sync/batch`. |
| 2 | Turn on airplane mode, save two check-ins. | Data and privacy says it is waiting for a network connection; Check-ins: "2 changes are waiting for a network connection." No request reaches the API. |
| 3 | Turn airplane mode off. | Within a few seconds, without tapping anything, Check-ins says "Up to date". |
| 4 | Connect to a Wi-Fi network without internet (or a captive portal not signed in to), save a check-in. | It waits for a network; Android does not report the network as validated. |
| 5 | Stop the API (`Ctrl+C`), save a check-in. | Check-ins: "Upload failed. FlowWave tries again at …" with a time 15–30 seconds later. |
| 6 | Wait for the retry time with the API still stopped. | After the second failure: "1 change could not be uploaded after several tries. Automatic retries stopped." with **Try again**. |
| 7 | Start the API, tap **Try again** on Check-ins. | "Up to date". The server has the check-in once (query below). |
| 8 | Stop the API, save a check-in, close FlowWave from the recent apps, start the API. | Within about a minute of the next due time (WorkManager may wait longer on battery), the check-in reaches the server without opening FlowWave. Opening FlowWave then shows "Up to date". |
| 9 | Save a check-in, then immediately close FlowWave from the recent apps while it is uploading (repeat a few times). | After reopening, each check-in is on the server exactly once. |
| 10 | With operations waiting (API stopped), open FlowWave while the background job runs (run it by hand, below), then start the API. | Both engines upload without errors; the API log shows at most one `POST /v1/auth/refresh` per expired access token and never `refresh_token_reused`. |
| 11 | Leave the phone unused for over 15 minutes with an operation waiting (API stopped), then start the API and open FlowWave. | The access token is refreshed and the operation uploaded; you stay signed in. |
| 12 | End the phone's session on the server (`psql "$DATABASE_URL" -c "UPDATE auth_sessions SET revoked_at_utc = now(), revoked_reason = 'revoked_by_user' WHERE revoked_at_utc IS NULL;"`), wait over 15 minutes for the access token to expire, then save a check-in. | Data and privacy: "Waiting until you sign in again." Nothing is deleted from the queue until you sign in again. |
| 13 | Health Connect: allow a record type, import, then withdraw the consent during the upload (airplane mode on, withdraw, airplane mode off). | No Health Connect upload after the withdrawal; the Health Connect category does not report a failure. |
| 14 | Import at least a week of Health Connect history. | The API log shows `POST /v1/health-imports` requests; with `adb shell` packet capture or the API's request log, requests above 8 KB carry `Content-Encoding: gzip`. |
| 15 | Sign out. | The queue and the per-category states are deleted; the background job is cancelled (below). |

### Background job

```bash
# Debuggable builds: WorkManager writes its job list to logcat.
adb shell am broadcast -a "androidx.work.diagnostics.REQUEST_DIAGNOSTICS" -p eu.flowwave.flowwave_mobile
adb logcat -d | grep -i "WM-DiagnosticsWrkr"
# Find FlowWave's job and run it now, ignoring its delay:
adb shell dumpsys jobscheduler | grep -B2 -A10 "eu.flowwave.flowwave_mobile/androidx.work"
adb shell cmd jobscheduler run -f eu.flowwave.flowwave_mobile <job id>
# Doze: force idle, then step through maintenance windows.
adb shell dumpsys deviceidle force-idle
adb shell dumpsys deviceidle step
adb shell dumpsys deviceidle unforce
```

Expected: one one-time job (unique name `flowwave-sync`, network constraint
"connected") while operations wait, none when the queue is empty or after
sign-out. Under Doze the job runs in a maintenance window, not before.

### Server check

```bash
psql "$DATABASE_URL" -c "SELECT id, version, recorded_at_utc FROM check_ins ORDER BY recorded_at_utc DESC LIMIT 10;"
```

Expected: one row per check-in, never two with the same ID.

### Logs

```bash
adb logcat -c
# ... run the checklist ...
adb logcat -d > /tmp/flowwave-logcat.txt
grep -i "flutter" /tmp/flowwave-logcat.txt | grep -i sync
```

Debug builds print lines such as `sync batchSent count=3` or
`sync operationRejected code=validation_failed:energy`: event names,
categories, codes and counts only. Release builds print none. Values,
notes, IDs, tokens or server messages in the log are a privacy bug.

## Results

| Date | Phone and Android version | Battery settings for FlowWave | Steps passed | Notes |
| --- | --- | --- | --- | --- |
| | | | | |
