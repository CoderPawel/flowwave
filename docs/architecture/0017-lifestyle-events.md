# 0017. Lifestyle events

- Status: Accepted
- Date: 2026-11-30
- Implements: roadmap step 7 ([prompt 7](../prompts/prompt-07-lifestyle-events.md)); builds on [0012](0012-data-model.md) (event tables), [0015](0015-flutter-app-architecture.md) and [0016](0016-self-check-in.md) (versioned whole-record writes)

## Context

Step 7 adds quick logs for meals, caffeine, exercise, rest and focus
sessions. Common events must take at most two taps, recent choices come
first, events can be edited, work offline, capture the time zone, and take an
optional note. Today gets quick actions.

Step 3 already created `meal_events`, `caffeine_events`, `rest_events`,
`focus_sessions` and `activity_sessions` (exercise, also imported from Health
Connect later). Only the seed, the export and the retention job use them so
far. Their choices do not match the prompt exactly:

| Prompt | Step 3 column | Gap |
| --- | --- | --- |
| Meal light, normal, heavy | `meal_events.size` small, medium, large; `meal_type` (breakfast …) required | The step 7 form does not ask the meal type |
| Caffeine coffee, tea, energy drink, other; optional amount | `caffeine_events.amount` small, medium, large | No drink column |
| Exercise light, moderate, intense; duration | `activity_sessions.intensity` light, moderate, hard; `activity_type` required; a data source required | The form asks no activity type; no source for manual entries yet |
| Rest short break, walk, nap, screen-free rest; duration | `rest_events.rest_type` short break, nap, relaxation, outdoor break, other | No walk, no screen-free rest |
| Focus session, manual start and stop | `focus_sessions` with `outcome` required once ended | — |

## Decision

### Choices and where they are stored

| Type | Choice (wire value: label) | Also | Table |
| --- | --- | --- | --- |
| `meal` | `small`: light, `medium`: normal, `large`: heavy (`size`) | — | `meal_events` |
| `caffeine` | `coffee`, `tea`, `energy_drink`, `other` (`drink`, new) | optional amount `small`, `medium`, `large` | `caffeine_events` |
| `exercise` | `light`, `moderate`, `hard`: intense (`intensity`) | duration 1–600 minutes | `activity_sessions` |
| `rest` | `short_break`, `walk` (new), `nap`, `screen_free` (new) (`rest_type`) | duration 1–720 minutes | `rest_events` |
| `focus` | — | start; end when stopped, at most 24 hours later | `focus_sessions` |

- The prompt's meal and exercise words are labels of the existing values, so
  no value is renamed and no data is converted: a light meal is stored as
  size `small`, intense exercise as intensity `hard`.
- `walk` and `screen_free` are new `rest_type` values; walking is not the same
  as an outdoor break, and screen-free rest is not the same as relaxation.
  The older values stay valid (rule 16).
- Questions the form does not ask are stored as missing with reason
  `not_recorded`, never guessed (rules 11 and 12): `meal_events.meal_type`
  (now optional, with `meal_type_missing_reason`),
  `activity_sessions.activity_type` (now optional, with
  `activity_type_missing_reason`), and a focus session's self-rating.
  Existing caffeine rows get `drink_missing_reason = not_recorded`.
- A caffeine amount the user leaves out is missing with reason
  `user_skipped`.
- Manual exercise uses the user's `manual_entry` data source
  (`source_key = 'manual_entry'`), created on the first manual exercise.
  Its `idempotency_key` is `manual_entry:<event id>`, so it can never collide
  with an imported record, and withdrawing a health data consent never
  deletes it.
- A focus session the user stops gets outcome `completed`: it ended when the
  user chose, and step 7 has no planned duration to end early against.
- Every event table gets an optional `note` of up to 280 characters, with the
  same rules as the check-in note (trimmed, counted in Unicode characters,
  never logged, exported to the user only).
- Times are zoned timestamps (rule 9). Meals and caffeine have one time;
  exercise and rest have a start and an end; a focus session has a start and,
  once stopped, an end. No time may be more than five minutes in the future.

### One idempotent write: `PUT /v1/life-events/{id}`

As for check-ins (0016), the phone sends the whole event with a version: 1
when created, plus one for each saved change. The body is the same for every
type:

```json
{
  "version": 2,
  "type": "caffeine",
  "startAt": { "utc": "…", "timeZone": "Europe/Warsaw", "utcOffsetMinutes": 60 },
  "endAt": null,
  "choice": "coffee",
  "amount": "medium",
  "note": null,
  "deleted": false
}
```

- The outcomes are the check-in ones: `created` 201; `unchanged`,
  `superseded` and `updated` 200; the same version with different content
  `idempotency_conflict` 409. The comparison moves to a shared
  `resolveVersionedWrite` in `@flowwave/core`, used by both.
- An ID belongs to one event: an ID used by another account, or by an event
  of another type, is a `conflict` on `id` (409). The type of an event never
  changes.
- Unlike a check-in, an event can be edited at any time, including its time:
  people log a meal or a walk afterwards.
- **Deleting** is a version with `deleted: true`, so it synchronizes and
  replays like any edit. The server sets `deleted_at_utc` (0012); the
  retention job purges tombstones after 90 days. A later version can undo a
  deletion, which is how "Undo" works after a quick log that was already
  uploaded.
- Rules live in `@flowwave/core` (`lifeEvents`) and are checked against
  `packages/core/test-vectors/life-events.json` by TypeScript and Dart tests.

### On the phone

- One local table, `life_events`, holds all five types: ID, type, choice,
  amount, start and end (each with zone and offset), note, deleted flag,
  version and `synced_version`. One table keeps "recent choices" and the
  day's list to one query; the server keeps its typed tables.
- Saving writes the row and, while signed in, its upload (outbox kind
  `life_event`, operation ID = event ID, replaced by newer versions) in one
  transaction, as in 0016.
- **Two taps.** Today shows a quick-log card: one button per type opens a
  sheet of choices, and tapping a choice saves at once with the time set to
  now. Exercise and rest are logged as just finished: the end is now and
  the start is the duration earlier, using the duration last used for that
  choice or a default (exercise 30, short break 10, walk 20, nap 20,
  screen-free rest 15 minutes). The focus button starts a session in one
  tap; the card then shows the running session and a Stop button.
- **Recent choices first.** Above the type buttons, the card shows up to four
  of the most recent distinct choices (type, choice, amount and duration);
  one tap logs the same again.
- **Feedback and undo.** A message confirms each log and offers Undo, which
  saves a deleted version. Haptic feedback as for check-ins.
- **Editing.** Today lists the day's events; tapping one opens an editor for
  the choice, the time, the duration (or a focus session's end), the
  caffeine amount and the note, with Delete.
- Times shown are wall-clock times in the zone the event was recorded in.
  A time the phone computes (the start of a just-finished walk) or the user
  edits gets the offset its own zone had at that moment, from the time zone
  database of the `timezone` package already used by reminders (0016), so a
  change across daylight saving time or an event recorded while travelling
  keeps a correct offset.
- Recent choices are ordered by when the event ended or happened, because
  exercise and rest are logged when they end.
- A focus session left running for more than 24 hours stops at 24 hours,
  the longest allowed; the confirmation offers the editor to correct it.
- Without an account, a deleted event is removed from the phone at once,
  because the server never had it. With an account, the deleted version
  stays until the server confirms it and is then removed. Undo saves the
  event again with a version above the deletion either way.
- A new quick log hides the previous confirmation, which would otherwise
  cover the bottom of the choice sheet.

### Manual sleep entry

The roadmap planned manual sleep entry (MVP F3) for step 7. It moves to step
8: `sleep_sessions` belongs to a data source and is deduplicated per source,
and how a manual night relates to an imported night of the same date is a
Health Connect question. Users without a wearable get it in step 8.

## Consequences

- Five event types share one endpoint, one outbox kind and one phone table;
  a new type needs a new value in each, not a new pipeline.
- Two `rest_type` values are added. PostgreSQL cannot drop enum values, so
  the down migration recreates the type after deleting rows that use them.
- `activity_sessions` now holds manual and imported exercise; readers tell
  them apart by the data source kind.
- The note is free text: never logged, never sent to analytics or telemetry,
  exported to the user, deleted with the event or the account.
- No new dependencies.

## Acceptance criteria

- Core and Dart tests run the shared vectors: every type and choice, missing
  and extra fields, durations, future times, notes, and the write rule.
- API tests: creation of each type, a repeat, a double submission, an edit
  of the time, a late older version, a conflicting retry, deletion and undo,
  another account's ID, an ID used by another type, and the manual data
  source.
- SQL tests: the new columns and constraints.
- Mobile tests: two taps for each type, recent choices first and logged in
  one tap, focus start and stop, editing, deletion and undo, offline save,
  retry after a network failure, and a repeated upload.
