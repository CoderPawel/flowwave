# Data flow

- Status: Accepted for the MVP
- Last updated: 2026-11-30

How data enters FlowWave, where it is stored, how it is turned into estimates,
and how it is synchronized. Components are described in the
[system overview](system-overview.md).

## Data by location

| Data | Origin | On device | Server (only if sync is on) | Never stored |
| --- | --- | --- | --- | --- |
| Check-ins: energy, focus, overload (1–10); optional mood, sleepiness, stress (1–5) and a note of up to 280 characters ([0016](0016-self-check-in.md)) | User | Yes | Yes | |
| Check-in reminder settings (on or off, up to four times) | User | Yes | No | Notification content beyond the fixed text |
| Meals (time, size: light / normal / heavy; optional note) ([0017](0017-lifestyle-events.md)) | User | Yes | Yes | Food descriptions, photos, calories, which meal it was |
| Caffeine (time, drink: coffee / tea / energy drink / other, optional rough amount: small / medium / large; optional note) ([0017](0017-lifestyle-events.md)) | User | Yes | Yes | Product names |
| Exercise (start, end, intensity: light / moderate / intense; optional note) ([0017](0017-lifestyle-events.md)); from Health Connect: start, end, activity type ([0018](0018-health-connect-import.md)) | User or Health Connect | Yes | Yes | GPS routes, exercise titles and notes from Health Connect, activity type for logged exercise |
| Rest and breaks (start, end, kind: short break / walk / nap / screen-free; optional note) ([0017](0017-lifestyle-events.md)) | User | Yes | Yes | |
| Focus sessions (start, end once stopped; optional note) ([0017](0017-lifestyle-events.md)) | User | Yes | Yes | Task names, documents, app names |
| Sleep sessions (start, end, stage minutes if available; manual entry: bedtime, wake time, optional note) ([0018](0018-health-connect-import.md)) | Health Connect or user | Yes | Yes | Sleep session titles and notes from Health Connect |
| Steps | Health Connect | Hourly totals with contributing apps | Same | Per-step samples, individual step records |
| Heart rate | Health Connect | 5-minute min / average / max and count with contributing apps; resting value as measured | Same | Raw beat-level samples |
| Screen use | `UsageStatsManager` | Per 30 minutes: screen-on time, unlocks, app switches, time per app category | Same | Package names, app names, raw events |
| Consent decisions | User | Yes | Yes | |
| Estimates and suggestions ([0022](0022-rhythm-engine-on-server.md)) | Computed on the server from synced data, with the server processing consent | Last results cached | Yes, derived and recomputable | Scores for users without the consent |

Each row gets a [data inventory](../privacy/data-inventory.md) entry in the
phase that implements it.

## Manual check-ins and life events

The user's tap is stored locally first, together with an outbox entry, in one
database transaction ([0007](0007-android-offline-first-storage.md)). Sync is
a separate, optional step.

```mermaid
sequenceDiagram
    actor U as User
    participant UI as Android UI (notification, widget, app)
    participant DB as On-device database
    participant W as Sync (app, or WorkManager job when closed)
    participant API as Sync API
    participant PG as PostgreSQL

    U->>UI: Rate energy 4, focus 3
    UI->>DB: One transaction: insert check_in and outbox operation
    UI-->>U: Saved (works offline)
    Note over W: Runs only while signed in and a validated network is available
    W->>DB: Read due operations (oldest first)
    W->>API: POST /v1/sync/batch (up to 100 operations, gzip above 8 KB)
    API->>PG: Per operation: apply through its own service (version or ID makes it idempotent)
    API-->>W: applied, replayed, rejected (code, field) or failed, per operation
    W->>DB: Remove applied and replayed operations, mark refused ones, back off failed ones
```

Since step 10 consent decisions, check-ins and lifestyle events are sent in
batches through `POST /v1/sync/batch`; the single endpoints below stay for
older app versions and are used when an API has no batch endpoint
([0021](0021-offline-first-synchronization.md)).

Check-ins (step 6) are written whole with `PUT /v1/check-ins/{id}`: the ID is
created on the phone when the form opens and each saved edit raises a version,
so a repeated or late request changes nothing and the highest version wins
([0016](0016-self-check-in.md)). A reminder notification only opens the form;
it carries a route name and fixed text, never data.

Lifestyle events (step 7) follow the same pattern with
`PUT /v1/life-events/{id}`: one body for meals, caffeine, exercise, rest and
focus sessions, a version per change, and deletion as a version with
`deleted: true`, so undo, edits and deletions replay safely in any order
([0017](0017-lifestyle-events.md)). The phone keeps all five types in one
`life_events` table; the server stores each in its own table. Values the
quick action does not ask for (which meal, which activity, a focus rating)
are stored as missing with reason `not_recorded`, and a caffeine amount left
out as `user_skipped`.

Skipping a check-in creates no row. When the estimate needs that input, it is
represented as missing with reason `user_skipped` or `not_recorded`
([0002](0002-time-and-missing-data.md)).

## Health Connect import

Implemented in step 8 ([0018](0018-health-connect-import.md)).

```mermaid
sequenceDiagram
    participant T as Trigger (app start, resume at most every 15 min, Sync now)
    participant S as Import service (Dart)
    participant HC as Health Connect (Kotlin channel)
    participant DB as On-device database
    participant Q as Outbox (one health_upload operation)
    participant API as POST /v1/health-imports

    T->>S: importNow()
    S->>HC: Granted permissions
    S->>DB: Consent log: which scopes are allowed
    alt consent without permission (switched off in Health Connect)
        S->>DB: New consent decision without that scope; clear its token
    end
    loop each type with consent and permission
        alt no token yet (first import or history)
            S->>HC: getChangesToken, then readRecords / aggregate over 30 (or 90) days
        else token
            S->>HC: getChanges (paged)
            alt token expired
                S->>HC: New token, read again from last success minus 1 day (at most 30 days)
            end
        end
        S->>S: Validate (shared rules), map zone, aggregate steps per hour and heart rate per 5 min
        S->>DB: Upsert by record key, tombstone deletions, state row (last success, error code)
    end
    S->>Q: Queue health_upload (only when signed in and rows are waiting)
    Q->>API: Waiting rows in batches of up to 200, with their sources
    API-->>Q: Result per record
    Q->>DB: Mark uploaded or rejected per record
```

Rules:

- Reading a type needs both its consent scope and its Health Connect
  permission. One changes token per type, so revoking one permission does not
  break the others; tokens are never shown or logged.
- Sleep, exercise and resting heart rate are keyed by Health Connect record
  ID and keep the writing app's package as their source
  (`health_connect:<package>`), so reading again creates no duplicates.
- Steps come from the aggregate API, which applies the user's app priority,
  so phone and band steps are counted once. Heart rate buckets pool every
  measurement of 5 minutes. Both belong to `health_connect:aggregate` and
  list the contributing packages in `data_origins`.
- An hour, 5 minutes or night without data has no row: it is missing, never
  zero. Sleep without detailed stages stores its stages as missing
  (`source_unavailable`). Values outside the allowed ranges are skipped and
  counted, never clamped.
- Times keep the recorded offset with a zone that has it at that instant: the
  phone's zone when it matches, otherwise `Etc/GMT∓h` or the first matching
  zone; no offset means the phone's zone.
- Imports work offline and without an account; the rows wait on the phone.
- FlowWave never writes to Health Connect.

## Screen-use aggregation

```mermaid
flowchart LR
    ev["UsageStatsManager.queryEvents (since last run, plus four hours of context)"] --> filter["Keep nine event types: screen, keyguard, foreground app, startup, shutdown"]
    filter --> intervals["Build screen-on intervals in memory, map each foreground package to a category with a local table"]
    intervals --> buckets["Split into 30-minute buckets: screen-on seconds, unlocks, app switches, seconds per category"]
    buckets --> db[("On-device database")]
    db -- "signed in, consented: POST /v1/device-usage" --> api["Sync API"]
    intervals -. "package names after categorizing, all other event types" .-> drop["Discarded in memory, never stored"]
```

- Needs the `device_usage` consent and Android's usage access, granted by the
  user in system settings. With the consent but without usage access, buckets
  are missing with reason `no_consent`; they are computed again if access
  arrives within three days. Without the consent nothing is read or stored.
- A WorkManager job runs every three hours when the battery is not low;
  collection also runs at app start, on return to the foreground (at most
  every 30 minutes) and from "Update now". Android keeps usage events only for
  a few days, so time older than three days that was never processed is
  missing with reason `source_unavailable`.
- Categories come, in order, from FlowWave's own package (`health`), a
  built-in package table, built-in prefixes, the category the app declares to
  Android, and otherwise `other`. The launcher and system UI count as screen
  time in no category.
- Per-app breakdowns are out of scope. Uploads carry only the bucket, its
  zone, the totals and the per-category seconds; the server key is the device
  and the bucket start, and a newer computation replaces an older one
  ([0019](0019-device-usage-aggregation.md)).

## Estimates and suggestions

```mermaid
flowchart LR
    inputs["Inputs for a time window: check-ins, sleep, life events, steps, heart rate, screen use"] --> m["Each input: present (value, source, time) or missing (reason)"]
    m --> rules["Domain rules: estimate, load, rhythm"]
    rules --> out["Result: score or insufficient_data, factors used, factors missing, history length, suggestion, disclaimer"]
```

- Computed on the server by `packages/analytics-engine`, only for users with
  an account, sync and the server processing consent
  ([0022](0022-rhythm-engine-on-server.md)). Capture still works fully
  offline; the phone caches the last results and says when they were
  computed.
- Results are derived data: they carry their calculation version and input
  window, are recomputed when late or edited inputs arrive, and are deleted
  when the consent is withdrawn.
- The rhythm engine (version 1, [0023](0023-rhythm-engine-v1.md)) reads the
  28 days before the analyzed day and the day itself, up to the calculation
  time; its formulas and thresholds are in
  [rhythm engine v1](../analytics/rhythm-engine-v1.md). Since step 11 it
  exists as pure functions; the API runs it from step 12 or 13.

## Synchronization, deletion, export

- Sync is off until the user creates an account and turns it on.
- Operations follow [0004](0004-offline-first-idempotent-sync.md): the
  client generates the operation ID; the server replays results for repeated IDs
  and rejects reused IDs with a different payload.
- Deleting an entry creates a tombstone that syncs like any other change.
- Turning sync off keeps local data and stops uploads. Deleting the account
  (`DELETE /v1/account`, current password required) deletes all server data
  for that user in one transaction and returns a deletion receipt
  ([0014](0014-consent-types-export-and-deletion.md)).
- The server export (`POST /v1/account/exports`) is a background job that
  writes all server data of the user as JSON (format
  `flowwave-account-export`, version 1, keyed by table and column names, no
  password or token hashes) and keeps it for 7 days. Data that exists only on
  the phone gets its own export with the local database in later steps.
- Withdrawing consent stops server imports of that data at once; the user can
  also have the data collected under it deleted.
- Signing out deletes the tokens and all registered local account data on the
  phone ([0013](0013-authentication-and-sessions.md)).
- On the phone, a change and its upload operation are written in one
  transaction while sync is on; the operation ID is the record ID. Signing in
  enqueues everything not uploaded yet. Network errors, `5xx` and `429` are
  retried with exponential backoff and jitter; refused changes (`400`, `403`,
  `404`, `409`, `422`) stay visible on the data and privacy screen
  ([0015](0015-flutter-app-architecture.md)).
- Since step 10 ([0021](0021-offline-first-synchronization.md)): record
  operations go in batches; after 8 failed attempts in a row (configurable) an
  operation becomes dead letter until the user taps "Try again" or saves a
  newer version; failures while the phone has no network are not counted;
  sync waits for a network and runs as soon as one returns; a WorkManager job
  syncs while the app is closed; the data and privacy screen shows the state
  of each data category. Conflict rules are listed in 0021.

### Synchronization state machine

Each queued operation:

```mermaid
stateDiagram-v2
    [*] --> Pending: change saved while signed in
    Pending --> Sending: due, signed in, network available
    Sending --> [*]: applied or replayed (operation removed, record marked synced)
    Sending --> Rejected: refused (validation, conflict, forbidden, not found)
    Sending --> Pending: transient failure, attempts below the limit (backoff with jitter)
    Sending --> DeadLetter: transient failure, attempt limit reached
    Sending --> Pending: no network, or 401 after refresh failed (not counted)
    Sending --> Pending: process killed (resent after restart, server replays)
    Rejected --> Pending: "Try again" or a newer version of the record
    DeadLetter --> Pending: "Try again" or a newer version of the record
    Pending --> [*]: sign-out deletes the queue
```

The scheduler:

```mermaid
stateDiagram-v2
    [*] --> SignedOut
    SignedOut --> Idle: sign-in
    Idle --> Syncing: enqueue, start, resume, due retry, sync now, background job
    Syncing --> Idle: queue empty
    Syncing --> WaitingForRetry: transient failure or lock held by the other engine
    Syncing --> WaitingForNetwork: network lost
    Syncing --> NeedsSignIn: session ended
    WaitingForRetry --> Syncing: retry due, sync now, network back
    WaitingForNetwork --> Syncing: network back
    NeedsSignIn --> Syncing: signed in again
    Idle --> SignedOut: sign-out
    WaitingForRetry --> SignedOut: sign-out
    WaitingForNetwork --> SignedOut: sign-out
    NeedsSignIn --> SignedOut: sign-out
```

## Time handling

- The device captures the instant in UTC, the IANA time zone, and the offset
  at the moment of the event.
- Local-day views use the zone stored with each event, so travel does not
  rewrite history.

## Assumptions

- Mi Fitness writes sleep sessions, steps, and heart rate to Health Connect on
  the owner's phone.
- Hourly background import is enough for day planning; the user can also
  refresh manually.

## Risks

| Risk | Mitigation |
| --- | --- |
| Health Connect read quotas, stricter in the background | Changes API instead of full re-reads; batch per data type; back off on quota errors. |
| Wearable data arrives late (Mi Fitness syncs irregularly) | Imports are idempotent and estimates are recomputed when late data arrives. |
| Usage events expire before collection | Collector runs several times a day; a gap is stored as missing. |
| Duplicate steps from several sources | Aggregate API with Health Connect data-source priority. |

## Non-goals

- Server-side analytics on health data.
- Real-time streaming from the band.
- Storing raw heart-rate samples or raw usage events.

## Acceptance criteria

- Re-running any import or sync step with the same input leaves the stored
  data unchanged (tested).
- Revoking a Health Connect permission or usage access stops that collection on
  the next run and marks the input as missing with reason `no_consent`.
- No stored table contains package names, window titles, URLs, file names,
  message contents, or keystrokes (checked by the core privacy guard and code
  review).
- Every stored event has a UTC instant, an IANA time zone, and an offset.
