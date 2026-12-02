# Security boundaries

- Status: Accepted for the MVP
- Last updated: 2026-11-30

FlowWave processes special-category personal data (health data under GDPR
art. 9) and behavior data. This document lists the trust boundaries, what
crosses each one, and the controls at each crossing.

## Trust zones

```mermaid
flowchart TB
    subgraph ext["Outside FlowWave control"]
        xiaomi["Xiaomi band, Mi Fitness app, Xiaomi cloud"]
    end

    subgraph os["Android OS (trusted platform)"]
        hc[("Health Connect")]
        usm["UsageStatsManager"]
        ks["Android Keystore"]
    end

    subgraph sandbox["FlowWave app sandbox (trusted)"]
        app["FlowWave app"]
        ldb[("On-device database, encrypted")]
    end

    subgraph net["Public network (untrusted)"]
        tls["HTTPS / TLS 1.2+"]
    end

    subgraph backend["FlowWave backend (trusted, opt-in)"]
        api["Sync API (NestJS)"]
        pg[("PostgreSQL, encrypted at rest")]
    end

    xiaomi -->|B0| hc
    hc -->|B1| app
    usm -->|B2| app
    app <-->|B3| ldb
    ks -.->|keys| app
    app <-->|B4| tls
    tls <--> api
    api <-->|B5| pg
```

## Boundaries and controls

| ID | Boundary | What crosses | Controls |
| --- | --- | --- | --- |
| B0 | Xiaomi to Health Connect | Sleep, steps, heart rate written by Mi Fitness | Outside FlowWave's control. FlowWave never talks to the band or the Xiaomi cloud. |
| B1 | Health Connect to app | Only the record types the user granted, and only the fields listed in [0018](0018-health-connect-import.md) | Per-type Health Connect permissions; matching consent scope in the consent log, both checked before every read; only read permissions are declared; permission rationale screen as required by Health Connect; the history permission is requested only by "Import older history", the background permission not before step 10; the Kotlin channel returns only the listed fields and reports errors as codes without messages ([0018](0018-health-connect-import.md)). |
| B2 | UsageStatsManager to app | Screen, keyguard, foreground-app, startup and shutdown events with the package name of foreground apps | `device_usage` consent plus usage access granted by the user in system settings; only nine event types are read, no class names or notification events; package names are mapped to a category in memory and never stored, logged or uploaded ([0019](0019-device-usage-aggregation.md)). |
| B3 | App to on-device storage | All user data | Database encrypted with SQLite3MultipleCiphers (ChaCha20-Poly1305) and a random 256-bit key kept in `flutter_secure_storage` (Android Keystore); the app refuses to open the database when the cipher is not active ([0015](0015-flutter-app-architecture.md)); excluded from Android cloud backup and device-to-device transfer; no health data in shared storage, logs, or notifications' lock-screen content. |
| B4 | App to network | Sync operations, auth tokens | Only when the user turned on sync; HTTPS with TLS 1.2+; no cleartext traffic in release builds (debug builds allow plain HTTP only to `10.0.2.2` and `localhost`); 15-minute opaque access tokens and single-use refresh tokens kept in `flutter_secure_storage` (Android Keystore; iOS Keychain, this device only); payloads checked by the privacy guard before upload. |
| B5 | API to database | Validated operations | Every route except health probes requires an access token; the user ID comes from the token, never from the request; server re-validates every payload (`parseSyncOperation`, privacy guard); per-user row scoping in every query plus composite foreign keys; only password hashes (Argon2id) and token hashes (SHA-256) are stored; database role with least privilege (no superuser, no DDL at runtime); encryption at rest and encrypted backups. |
| B6 | Logs, crash reports, analytics | Diagnostics | No third-party analytics or advertising SDKs in the MVP; logs and crash reports contain no health values, no tokens, and no identifiers beyond a random installation ID. |

## Authentication and account controls

Implemented in step 4 ([0013](0013-authentication-and-sessions.md),
[0014](0014-consent-types-export-and-deletion.md)) and covered by tests in
`apps/api/test` and `apps/mobile/test/features/auth`. Items marked *recommended* are
not implemented yet.

| Control | Status |
| --- | --- |
| Argon2id password hashes (OWASP minimum parameters, rehash on change); same response and timing for unknown emails | Implemented |
| Opaque access tokens (15 minutes) and refresh tokens (30 days, single use), stored only as SHA-256 hashes | Implemented |
| Refresh token reuse revokes the whole session and is audited | Implemented |
| Sign-out of one device, another device, or all devices; takes effect immediately | Implemented |
| Rate limits per IP, per email (failed sign-ins), and per user (export, deletion); `429` with `Retry-After` | Implemented (in memory, one API instance) |
| Audit events for sign-in, sign-out, session revocation, reuse, consent, export, deletion; no health values, tokens, passwords, emails, or IPs | Implemented |
| Password re-entry before account deletion | Implemented |
| Consent checked by every import repository; withdrawal stops imports at once | Implemented |
| Retention: ended sessions 30 days, export files 7 days, tombstones 90 days | Implemented |
| Email verification, password reset, multi-factor sign-in | *Recommended* before an open launch; needs email delivery |
| Shared rate-limit store | *Recommended* before running more than one API instance |
| Breached-password check | *Recommended*; needs a privacy-preserving lookup decision |

## Mobile app controls

Implemented in steps 5 to 8 ([0015](0015-flutter-app-architecture.md),
[0016](0016-self-check-in.md), [0017](0017-lifestyle-events.md),
[0018](0018-health-connect-import.md)) and covered by tests in
`apps/mobile/test`.
Items marked *recommended* are not implemented yet.

| Control | Status |
| --- | --- |
| Local database encrypted; key in Android Keystore-backed secure storage; no unencrypted fallback | Implemented |
| A wrong or lost key is detected; local data is reset only after the user confirms | Implemented |
| Android backup disabled for the database and the key | Implemented |
| Nothing leaves the phone without an account; consent applies on the phone at once | Implemented |
| Upload queue keyed by record ID (idempotent); refused changes stay visible, never retried silently | Implemented |
| Sync retries with jittered backoff, gives up after a configurable number of attempts (dead letter) and retries refused or stopped changes only when the user taps "Try again" ([0021](0021-offline-first-synchronization.md)) | Implemented |
| Sync logs on the phone take enumerated events, categories, stable codes and counts only, and are printed in debug builds only; API request logs keep id, method, path, status and duration, now also for Health Connect uploads, which a too broad path filter used to skip | Implemented |
| Token refresh holds a lock shared by the app and the background sync engine and re-reads the stored tokens first, so a single-use refresh token is never sent twice | Implemented |
| Sign-out deletes tokens and account data, warning about changes not uploaded yet | Implemented |
| Screens show localized messages for each failure type, never raw server messages; stored errors are stable codes | Implemented |
| Every column stored on the phone is listed in the data inventory (checked by a test) | Implemented |
| Check-ins are written whole with a version per edit; a repeated request changes nothing, and the same version with different content is refused ([0016](0016-self-check-in.md)) | Implemented |
| The check-in note is limited to 280 characters, never logged, and never sent to analytics or telemetry | Implemented |
| Lifestyle events are written whole with a version per change, deletions included; an event ID belongs to one account and one type, and reusing it otherwise is refused ([0017](0017-lifestyle-events.md)) | Implemented |
| Lifestyle event notes follow the check-in note rules; event payloads are checked for forbidden fields such as URLs and window titles | Implemented |
| Without an account a deleted event is removed from the phone at once; with an account it is removed once the server has the deletion | Implemented |
| Reminders need the notifications consent and Android's permission; withdrawing the consent cancels them; their text is fixed and their payload is a route name the app checks against a list | Implemented |
| Health Connect is read only with both the consent scope and the permission; a permission switched off in Health Connect withdraws its consent scope at the next import and stops reading it ([0018](0018-health-connect-import.md)) | Implemented |
| Imported Health Connect records are checked with the server's rules on the phone; values out of range are skipped and counted, never clamped or invented | Implemented |
| Health Connect diagnostics show states, times, error codes and counts only: no values, changes tokens or record IDs | Implemented |
| Disconnecting Health Connect withdraws the consent, revokes the permissions and can delete the imported data on the phone and, through the withdrawal, on the server | Implemented |
| Screenshot blocking (`FLAG_SECURE`) on screens with health data | *Recommended*; the check-in screens exist since step 6, the event editor since step 7 and the Health Connect screens since step 8, to be decided in the security review (step 17) |
| App lock (device credential or biometrics) | *Recommended* before the pilot; needs a decision on recovery |
| Certificate pinning | *Recommended* to evaluate in the security review (step 17) |
| Export of phone-only data | *Recommended*; planned with the first phone-only data |
| Estimates computed on the server only with their own consent; withdrawal deletes the results ([0022](0022-rhythm-engine-on-server.md)) | Decided; the engine exists since step 11 but nothing runs it yet; consent and deletion arrive with its integration (step 12 or 13, [0023](0023-rhythm-engine-v1.md)) |

## Threats and mitigations

| Threat | Example | Mitigation |
| --- | --- | --- |
| Spoofing | Someone calls the API as another user | Global authentication guard; user ID taken from the token, never from the payload; other users' sessions and exports answer `404`. |
| Spoofing | Password guessing | Argon2id; 5 failed sign-ins per email and 10 sign-ins per IP per 15 minutes. |
| Spoofing | Stolen refresh token | Single-use refresh tokens; reuse revokes the session for both the thief and the user. |
| Tampering | Replayed or altered sync operations | Idempotency log keyed by operation ID with payload fingerprint; conflicting reuse rejected. Check-ins and lifestyle events: version per edit, the same version with different content rejected. |
| Repudiation | Dispute over what the user consented to | Append-only consent log with policy version and zoned timestamp; updates blocked by a database trigger. |
| Information disclosure | Lost phone, cloud backup, logs | Encrypted local database, backup exclusion, no health data in logs or lock-screen notifications. |
| Information disclosure | Collecting more than needed | Data inventory as the source of truth; privacy guard rejects forbidden fields; screen use aggregated in memory. |
| Denial of service | Very large sync batches, request floods | Request rate limits on the API (implemented); Health Connect imports limited to 200 records and 50 sources per request (implemented, step 8); sync batches limited to 100 operations, request bodies to 100 KB after inflating gzip (implemented, step 10). |
| Elevation of privilege | Database compromise through the API | Least-privilege database role; parameterized queries only. |

## User rights (GDPR)

| Right | How FlowWave supports it |
| --- | --- |
| Consent and withdrawal | Separate consent for health data (per source and scope), device usage, notifications, and analytics, each with a version and timestamp; withdrawal stops server imports at once and can delete the data collected under it. |
| Access and portability | Server export job with all server data as documented JSON, kept 7 days; export of phone-only data in later steps. |
| Erasure | Delete local data in the app (sign-out removes it); delete the account with the password to remove all server data at once, with a deletion receipt. |
| Minimization | Only fields listed in the data inventory are collected. |

## Assumptions

- The Android OS, Health Connect, and Android Keystore are trusted.
- The server is hosted in the EU when sync is launched; the provider is chosen
  in the API phase.

## Risks

| Risk | Mitigation |
| --- | --- |
| Rooted or compromised device | Out of scope to fully prevent; encryption at rest limits casual extraction. |
| Mi Fitness or Xiaomi cloud handles data differently than FlowWave | Stated in onboarding: FlowWave reads only what Mi Fitness already put in Health Connect. |
| Future features pressure to collect app names or content | Requires a new decision note and inventory change; the privacy guard and the project rules forbid content data. |

## Non-goals

- Protecting data on a device the attacker fully controls.
- End-to-end encryption of server backups in the MVP (a later decision note may
  add it).

## Acceptance criteria

- Android manifest disallows cleartext traffic and excludes the database from
  backups (checked in phase 1 review).
- A test proves that sync payloads containing forbidden fields are rejected on
  both the device and the server.
- A test proves that a Health Connect data type with revoked permission is not
  read and loses its consent scope (`health_import_service_test.dart`,
  implemented in step 8); the rhythm engine reports it as missing with the
  reason it is given, such as `no_consent` (`rhythmEngine.test.ts`, step 11),
  and the API passes that reason once it runs the engine (step 12 or 13).
- Logs from a full test run contain no health values (checked in CI by
  grepping test log output for known test values).
- Account deletion removes every row for the user (existing SQL test, extended
  for each new table).
