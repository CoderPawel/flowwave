# 0016. Self check-in

- Status: Accepted
- Date: 2026-11-29
- Implements: roadmap step 6 ([prompt 6](../prompts/prompt-06-check-in.md)); refines [0004](0004-offline-first-idempotent-sync.md) for whole-record entities; builds on [0012](0012-data-model.md), [0014](0014-consent-types-export-and-deletion.md) and [0015](0015-flutter-app-architecture.md)

## Context

Step 6 adds the self check-in: energy, focus and overload on a 1–10 scale,
optional mood, sleepiness and stress on a 1–5 scale, and an optional note of
up to 280 characters. It must take at most 8 seconds, work offline, be
editable for 15 minutes, open from a reminder notification, and upload
through the write queue without duplicates.

The `check_ins` table from step 3 holds an earlier form: energy on a 1–5 scale
and sleep duration, read by energy estimate version 1. That form and its
estimate must keep working (rule 16).

## Decision

### Two form versions in one table

`check_ins` gets a `form_version` column. Version 1 is the existing form;
version 2 is the step 6 form. Rows of both versions stay valid; energy
estimate version 1 keeps reading version 1 rows, and step 12 adds the
estimate for version 2.

| Column | Version 1 | Version 2 |
| --- | --- | --- |
| `self_reported_energy` (1–5), `sleep_duration_*` | value or missing reason, as before | always empty |
| `energy_level`, `focus_level`, `overload_level` (1–10) | always empty | required |
| `mood_level`, `sleepiness_level`, `stress_level` (1–5) and their `*_missing_reason` | always empty | value or missing reason |
| `note` (up to 280 characters) | always empty | optional |

CHECK constraints in the migration enforce this table. Scale anchors shown to
the user, which describe self-reports and not assessments (rules 1 and 2):

| Value | 1 | Highest |
| --- | --- | --- |
| Energy | drained | full of energy (10) |
| Focus | scattered | fully focused (10) |
| Overload | calm | overwhelmed (10) |
| Mood | very low | very good (5) |
| Sleepiness | wide awake | very sleepy (5) |
| Stress | none | very high (5) |

The three main values have no "missing" state: the check-in cannot be saved
without them, and the form preselects nothing, so no value is ever invented
(rule 11). A skipped optional value is stored as missing with the reason
`user_skipped` (rule 12); on the wire it is `null`, because the form can
produce no other reason.

### One idempotent write: `PUT /v1/check-ins/{id}`

The phone sends the whole check-in each time: its client-generated ID, a
`version` (1 when created, plus one for each saved edit), `recordedAt`,
`changedAt` (when this version was saved), and the values. The server
compares the version with the stored row:

| Stored row | Outcome | Status |
| --- | --- | --- |
| none | `created` | `201` |
| same version, same content | `unchanged` (a retry or a double submission) | `200` |
| same version, different content | `idempotency_conflict` | `409` |
| higher version | `superseded`: nothing changes, the stored row is returned | `200` |
| lower version | `updated` | `200` |
| belongs to another account | `conflict` on `id` | `409` |

This refines 0004 for entities that are always written whole. The identity of
an operation is the pair (check-in ID, version), and the row itself records
the version it is at, so no separate entry in `applied_sync_operations` is
needed. A later version always contains the full state, so applying versions
in any order, any number of times, ends in the same row. Not keeping an
operation log also means a note the user edits out is not kept elsewhere.
Step 10 can carry the same rule in its batch endpoint.

### Validation shared by phone and server

`@flowwave/core` (`checkIn`) holds the scales, the note limit, the edit window
and the write rule above. The cases in
`packages/core/test-vectors/check-in.json` are checked by the TypeScript tests
and the Dart tests, so both sides accept and reject the same check-ins.

- The note is trimmed; an empty note is no note. It may have at most 280
  Unicode code points, the unit PostgreSQL's `varchar(280)` counts (an emoji
  is one character, not two), and must not contain NUL characters.
- `recordedAt` and `changedAt` carry the IANA zone and offset (rule 9) and
  must not be more than five minutes in the future.

### Edit within 15 minutes

A check-in can be changed until 15 minutes after `recordedAt`. The window is
measured with `changedAt`, the phone's time of the edit, so an edit made
offline counts when it was made, not when it reaches the server. The server
rejects a version whose `changedAt` is before `recordedAt` or more than 15
minutes after it, and a version that changes `recordedAt`.

### On the phone

- A local `check_ins` table holds the same values plus `synced_version`, the
  highest version the server confirmed.
- Saving writes the row and, while sync is on, the outbox operation in one
  transaction. The operation ID is the check-in ID, as in 0015: a later
  version replaces the queued payload. A sent operation is removed only if
  its payload did not change while it was in flight; otherwise the newer
  version is sent next.
- Signing in queues every check-in the server does not have in its latest
  version. Signing out removes check-ins with the other account data, after
  the warning about changes not uploaded yet.
- **Duplicate protection.** The check-in ID is created when the form opens,
  so tapping Save twice saves one check-in; saving the same values again is a
  no-op, and Save is disabled while saving. Opening a new check-in within 15
  minutes of the last one opens that one for editing instead, so a reminder
  and a manual check-in a minute apart do not create two.
- **Speed.** Four taps: energy, focus, overload, Save. Each scale is a grid of
  buttons at least 56 dp high, the optional part is collapsed, and nothing
  else is required. A widget test checks the four-tap flow.
- **Feedback.** After saving, a message confirms it and offers to edit, the
  phone gives haptic feedback, and screen readers announce it.
- **Accessibility.** Every scale button has a label such as "Energia: 7 z 10"
  and a selected state; the end points include their anchors.

### Reminders and the deep link

Reminders are off by default. In Settings the user turns them on and picks up
to four times a day. They need the `notifications` consent (0014), asked for
when turning reminders on, and the Android notification permission.
Withdrawing the consent cancels them. A reminder shows fixed text and no
data. Tapping it opens the new check-in form (`/check-in/new`), also when the
app was closed. The notification carries only that route name, and the app
opens only routes it knows. Reminders are inexact (no exact-alarm
permission), are scheduled in the device's time zone, and are scheduled again
at startup and when the app returns to the foreground, so a change of time
zone or time list takes effect.

- The phone keeps `reminders_enabled` and `reminder_times` (minutes after
  midnight, sorted, at most four) in its settings row. Reminders exist only
  while both settings and the consent allow them; the app compares what it
  scheduled with what it should schedule after every change of either.
- Signing out deletes the consent log with the other account data, so it also
  cancels reminders; the user turns them on again after signing in.
- A reminder tapped before the welcome flow is complete opens nothing.
- If Android refuses the permission, reminders stay off and the app says
  where to allow notifications. If notifications cannot be set up or a
  schedule fails, Settings says so; a failed schedule is retried on the next
  change or return to the foreground.
- Android build: `compileSdk` is at least 37 and core library desugaring is
  on, both required by `flutter_local_notifications`; the manifest declares
  `RECEIVE_BOOT_COMPLETED` and the plugin's receivers so reminders survive a
  restart. `POST_NOTIFICATIONS` comes from the plugin's manifest.

## Dependencies

| Dependency | Why it is required |
| --- | --- |
| `flutter_local_notifications` (mobile) | Shows and schedules the reminder notifications and reports which one opened the app; the platform has no Flutter API for local notifications. Widely used and maintained. |
| `timezone` (mobile) | Daily reminders are scheduled in the device's IANA time zone; required by `flutter_local_notifications` for scheduled notifications. |
| `desugar_jdk_libs` (Android build only) | Core library desugaring, required by `flutter_local_notifications` for `java.time` on older Android versions. Not a Dart dependency. |

## Consequences

- Version 1 and version 2 check-ins coexist until step 12 decides how the
  estimates use them.
- A check-in has one writer, the phone that created it. If two phones ever
  edit the same check-in, which step 6 does not allow, equal versions with
  different content are refused and shown as refused changes.
- The note is free text and may contain anything the user types. It is never
  logged (the API logs no bodies), never sent to analytics or telemetry,
  appears only in the user's export, and is deleted with the check-in or the
  account.

## Acceptance criteria

- API tests: creation, a repeated request, a double submission, an edit, an
  older version arriving late, a conflicting retry, another account's ID, the
  edit window, and every validation rule.
- SQL tests: both form versions and every constraint above.
- Mobile tests: offline save, retry after a network failure, duplicate
  submissions, editing within and after 15 minutes, upload after sign-in, the
  four-tap flow, Polish labels, and opening the form from a reminder.
