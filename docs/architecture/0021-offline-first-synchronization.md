# 0021. Offline-first synchronization

- Status: Accepted
- Date: 2026-12-02
- Implements: roadmap step 10 ([prompt 10](../prompts/prompt-10-sync.md)); builds on [0004](0004-offline-first-idempotent-sync.md), the write queue of [0015](0015-flutter-app-architecture.md), the versioned writes of [0016](0016-self-check-in.md) and [0017](0017-lifestyle-events.md), the batch uploads of [0018](0018-health-connect-import.md) and [0019](0019-device-usage-aggregation.md), and the token rotation of [0013](0013-authentication-and-sessions.md)

## Context

Since step 5 the phone writes every change to its own table and, while signed
in, to `outbox_operations` in the same transaction. `SyncService` drains the
queue oldest first while the app is open: network errors, `5xx` and `429`
retry with exponential backoff up to one hour, `401` pauses until the next
sign-in, other `4xx` mark the operation rejected. Every endpoint is
idempotent: check-ins and lifestyle events by ID and version, consent
decisions by ID, Health Connect records and usage buckets by a server key.

Prompt 10 adds jitter, batch uploads, network awareness, retry after a
restart, a dead-letter state after a configurable number of failures, manual
retry, a status per data category, documented conflict rules, no sensitive
values in logs, compression of large health batches, a configurable maximum
batch size, a state-machine diagram and tests for network loss, process
termination, duplicate requests, partial batch failure, token expiry and
consent withdrawal during sync. 0015 planned a generic sync endpoint and a
background sync job for this step.

## Decision

### Operations and idempotency keys

- An outbox operation's ID is its idempotency key and is unique on the phone
  (primary key). For check-ins, lifestyle events and consent decisions it is
  the record's client-generated UUID; the server applies a version or a
  decision once, so a repeat changes nothing. Health Connect and device usage
  each have one queued operation (`health-upload`, `device-usage-upload`)
  whose rows wait in their own tables; each row carries its own server key
  (`hc:…`, `device_usage:<device>:<bucket start>`).
- Statuses: `pending`, `rejected` (refused by the server for good) and the new
  `dead_letter` (gave up after too many failed attempts). Nothing is sent
  twice at the same time: runs are serialized within the app and, through a
  lock in the Android process (`sync`, 2-minute lease renewed before every
  request), across Flutter engines. A run that finds the lock held stops and
  tries again in 30 seconds.

### Batches

- **New endpoint `POST /v1/sync/batch`** for the record kinds `consent_decision`,
  `check_in` and `life_event`: up to 100 operations, applied in order, each
  through the same service and validation as its single endpoint, each with
  its own result (`applied`, `replayed`, `rejected` with code and field, or
  `failed` for an unexpected server error). One invalid operation never
  blocks the others. The single endpoints stay for older app versions.
- The phone groups consecutive due operations of these kinds into one
  request. Health Connect records and usage buckets keep their own batch
  endpoints.
- Fallback: when the API answers the batch endpoint with `404` (an older
  server), the phone sends single requests for the rest of the process; when
  it refuses a batch as a whole (`400`, `413`), that group is sent singly, so
  one malformed operation is refused alone.
- **Maximum batch size** is one setting (`FLOWWAVE_SYNC_MAX_BATCH_SIZE`,
  default 200), clamped to each endpoint's limit: 100 operations, 200 Health
  Connect records, 200 usage buckets. A request body also stays under 90 KB
  before compression, below the API's 100 KB limit, which applies to the
  decompressed body.

### Compression

Requests to `POST /v1/health-imports`, `POST /v1/device-usage` and
`POST /v1/sync/batch` larger than 8 KB (`FLOWWAVE_SYNC_COMPRESS_ABOVE_BYTES`)
are sent gzip-compressed with `Content-Encoding: gzip`. The API's JSON parser
already inflates gzip and enforces its size limit after inflating, so a
small compressed body cannot expand into a large one. No new dependency:
gzip is part of `dart:io` and of Express.

### Retries, jitter and dead letter

- A transient failure (network, timeout, `5xx`, `429`, a `failed` batch
  result) adds one attempt and waits `d/2 + random(0, d/2)` with
  `d = min(1 hour, 30 s × 2^(attempts − 1))` ("equal jitter"), or the
  server's `Retry-After`. Later operations wait, so the order is kept.
- After `FLOWWAVE_SYNC_MAX_ATTEMPTS` (default 8, about two hours of
  retrying) the operation becomes `dead_letter` and the queue moves on.
- Failures while the phone reports no network do not count as attempts.
- **Manual retry** per data category on the data and privacy screen makes
  its dead-letter and rejected operations pending again with zero attempts,
  then syncs. "Sync now" retries everything that is pending at once.
- `401` after the token refresh failed: nothing is counted, operations stay
  pending until the user signs in again.

### Network awareness and runs

- A Kotlin channel reports whether Android has a validated internet
  connection (`ConnectivityManager`, `ACCESS_NETWORK_STATE`, a normal
  permission). Without one the scheduler does not run and the status says
  "waiting for network"; when a network returns, network backoffs are reset
  and sync runs at once.
- Runs: at startup, after each enqueue, after sign-in, when the app returns
  to the foreground, when a retry becomes due, when the network returns, on
  "Sync now", and in the background job below.

### Retry after restart and background sync

- The queue, attempts and next attempt times are in the database, so a
  restart continues where the last run stopped. An operation in flight when
  the process dies was not marked; it is sent again and the server's
  idempotency turns the repeat into a replay.
- While operations are pending and the user is signed in, a one-time
  WorkManager job (`flowwave-sync`, needs a connected network) is kept
  scheduled for the next due time; it is cancelled when the queue is empty or
  at sign-out. When the app is running the job asks it to sync; otherwise a
  headless Flutter engine runs `syncBackgroundMain` and reports whether
  operations remain, and WorkManager retries with exponential backoff (also
  after 8 minutes without an answer). Scheduling from the app replaces the
  job (`REPLACE`), so the latest due time counts; scheduling from inside the
  running job appends (`APPEND_OR_REPLACE`), so the job does not cancel
  itself.
- **Two engines and rotating refresh tokens:** a refresh token is single-use
  and reuse signs every device out (0013). The token refresh therefore takes a
  lock held in the Android process, shared by both engines, and re-reads the
  stored tokens after acquiring it: if the other engine already refreshed, its
  tokens are used; if the other engine signed out, this one signs out too.
  The lock (`auth-refresh`) has a 30-second lease, so an engine that dies
  cannot block the other. Without the Kotlin plugin (tests, other platforms)
  both locks are local to the engine.
- The Health Connect background import planned for this step in the roadmap
  is not included: it needs `READ_HEALTH_DATA_IN_BACKGROUND`, its own consent
  text and device testing; it stays a separate change.

### Consent withdrawal during sync

- The Health Connect and device usage uploads check the consent before every
  batch, not only once per run, and stop when it was withdrawn.
- A Health Connect record or usage bucket the server refuses with
  `consent_required` stays pending instead of rejected, so it is sent once
  the consent is given again, or deleted with the withdrawal. The upload
  stops for that run.
- A check-in or lifestyle event refused with `consent_required` inside a batch
  is rejected like any refusal and can be sent again with "Try again".
- A withdrawal with deletion is itself a queued consent decision; the server
  deletes the data when it records it (0014).

### Status per data category

Categories: consents, check-ins, lifestyle events, Health Connect data, phone
usage. Each shows one state from the queue and a new table
`sync_category_states` (last successful upload, last attempt, last error
code): up to date, waiting, waiting for network, retrying at a time, needs
sign-in, refused, or failed (dead letter), with "Try again" for the last two.

### Conflict rules

The phone is the primary writer; the server never changes a record the phone
sent. Only consent history is read back from the server.

| Data | Key | Rule |
| --- | --- | --- |
| Consent decisions | Decision ID | Append-only. A repeat is a replay; the same ID with other content is refused (`conflict`). At sign-in the server's history is merged into the phone's. |
| Check-ins, lifestyle events | Record ID + version | The highest version wins in any order; a lower version is `superseded`; the same version with other content is refused. A deletion is a version. |
| Health Connect records | Server key per record | The newer `sourceUpdatedAt` wins; a deletion in Health Connect is a tombstone with its own time. |
| Usage buckets | Device + bucket start | The newer `computedAt` wins; one phone's buckets never overwrite another's. |

### Logs

- Phone: sync events go through `SyncLog`, which accepts only enumerated
  fields: category, operation kind, outcome, error code, attempt number,
  counts. It is printed only in debug builds. Payloads, IDs, tokens and
  server messages are never logged; a test checks it with marked values.
- API: request logs keep id, method, path, status and duration only. The
  filter that skipped the health check also skipped `/v1/health-imports`; it
  now matches `/v1/health` exactly.

### State machine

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
    Rejected --> Pending: manual retry or a newer version of the record
    DeadLetter --> Pending: manual retry or a newer version of the record
    Pending --> [*]: sign-out deletes the queue
```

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

### Storage

Phone database version 6: `outbox_operations.status` gains `dead_letter`; new
table `sync_category_states` (category, last success, last attempt, last
error code), removed at sign-out. No server schema change.

## Consequences

- One more endpoint and one more Kotlin plugin and worker; a second Flutter
  engine can run sync in the background, coordinated by the process lock.
- Operations from older app versions keep working through the single
  endpoints.
- Dead-letter operations wait for the user; the data and privacy screen says
  so per category.
- Background sync runs at most when Android allows it under Doze and App
  Standby; the app still syncs on every start and resume.

## Acceptance criteria

- Dart tests: backoff with jitter bounds, dead letter after the configured
  attempts, manual retry, offline failures not counted, batches grouped and
  split by size, per-operation results; network loss, process termination
  (a reopened database file), duplicate requests (replays complete the
  operation), partial batch failure, token expiry (refresh, then pause until
  sign-in), consent withdrawal during a Health Connect upload; compression
  above the threshold only; the configuration clamps; no marked value in the
  sync log; one token refresh across two sessions sharing the lock.
- API tests: the batch endpoint (applied, replayed, rejected per operation,
  order, envelope validation, authentication), gzip bodies accepted and the
  limit enforced after inflating, request logs without bodies.
- Widget tests: status per category, "Try again", waiting for network.
- [Physical-device testing steps](../testing/sync-device-testing.md).
