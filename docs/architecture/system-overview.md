# System overview

- Status: Accepted for the MVP
- Last updated: 2026-11-27

FlowWave learns a person's own daily rhythm of energy, focus, load, recovery,
sleep, activity, screen use, meals, and rest, and turns it into explained
suggestions for planning the day. It is a self-observation tool, not a medical
device (see [`docs/product/vision.md`](../product/vision.md)).

Related documents: [data flow](data-flow.md),
[security boundaries](security-boundaries.md),
[MVP scope](../product/mvp-scope.md), and the decision notes listed in the
[index](README.md).

## Context

```mermaid
flowchart LR
    user(["Person using FlowWave"])

    subgraph phone["Android phone"]
        band["Mi Band"] -->|Bluetooth| mifit["Mi Fitness app (Xiaomi)"]
        mifit -->|writes| hc[("Health Connect")]
        usage["UsageStatsManager (usage events)"]
        app["FlowWave app (Flutter, Android)"]
        local[("On-device database")]
        hc -->|"read with consent"| app
        usage -->|"read with usage access"| app
        app <--> local
    end

    user -->|"check-ins, meals, caffeine, exercise, rest"| app
    app -->|"opt-in sync over HTTPS"| api["FlowWave Sync API (NestJS)"]
    api <--> db[("PostgreSQL")]

    web["Web panel (Next.js, later)"] -.-> api
    win["Windows agent (later)"] -.-> api
    ios["iOS app (later)"] -.-> api
```

Dashed components are not part of the MVP.

## Components

| Component | Responsibility | Technology | Decision |
| --- | --- | --- | --- |
| Android app | All user-facing features; data capture works fully offline; owns the user's primary copy of the data | Flutter, with Kotlin platform channels where needed | [0009](0009-flutter-mobile-app.md), [0007](0007-android-offline-first-storage.md) |
| Health Connect adapter (in app) | Reads sleep, steps, heart rate, and exercise sessions written by Mi Fitness or other apps | Health Connect Jetpack client behind a Kotlin method channel; import in Dart | [0006](0006-health-connect-wearable-gateway.md), [0018](0018-health-connect-import.md) |
| Screen-use collector (in app) | Turns usage events into 30-minute buckets: screen-active time, unlocks, app switches, seconds per app category; runs in a WorkManager job and in the app | Android `UsageStatsManager` behind a Kotlin method channel; aggregation in Dart | [0019](0019-device-usage-aggregation.md), [data flow](data-flow.md#screen-use-aggregation) |
| Domain rules | Time handling, explicit missing data, consent, privacy guard, idempotent sync, explained estimates | `@flowwave/core` (TypeScript), mirrored in Dart with shared test vectors | [0001](0001-monorepo-and-shared-core.md)–[0004](0004-offline-first-idempotent-sync.md) |
| Sync API | Optional backup and sync; idempotent operation intake; export and account deletion | NestJS on Node.js | [0008](0008-nestjs-sync-api.md) |
| Rhythm engine (steps 11–14) | Rhythm, Energy Score, Intensity Debt and recommendations with explanations, from synced data, with its own consent | `packages/analytics-engine` (TypeScript), run by the API | [0022](0022-rhythm-engine-on-server.md), [0023](0023-rhythm-engine-v1.md) |
| Database | Server copy for users who opt in to sync | PostgreSQL with Prisma | [0010](0010-prisma-schema-and-data-access.md) |
| Web panel (later) | Larger views of rhythm and patterns | Next.js | Decision note before work starts |
| Windows agent (later) | Active and idle minutes from the system idle timer | To be decided | Decision note before work starts |
| iOS app (later) | Same features with Apple Health | To be decided | Decision note before work starts |

## Domain vocabulary

All of these are personal estimates, not clinical measures.

| Term | Meaning in FlowWave |
| --- | --- |
| Energy | Self-rated energy (1–5), optionally combined with sleep relative to the person's own goal into an energy estimate. |
| Focus | Self-rated ability to concentrate (1–5). |
| Load | How demanding a recent period was, from observable inputs: length of uninterrupted work or screen blocks, time since the last break, and heart rate above the person's own resting level. |
| Overload | A load estimate above the person's own usual range. Shown as "higher load than usual", never as a condition. |
| Recovery | Inputs associated with returning to baseline: breaks, rest events, movement, sleep. |
| Rhythm | The person's typical energy and focus by time of day, computed from their own history. |
| Check-in | A quick self-rating of energy and focus. |
| Life event | A logged meal, caffeine intake, exercise, or rest period. |

## Planned repository layout

```text
apps/mobile/         Flutter app, Android first
apps/api/            NestJS API with Prisma
apps/web/            Next.js web panel
packages/contracts/  OpenAPI contract generated from the API
packages/analytics-engine/  Rhythm, Energy Score, Intensity Debt, recommendations
infrastructure/docker/      Local PostgreSQL via Docker Compose
packages/core/       Shared domain rules (exists)
db/                  PostgreSQL migrations and SQL tests (exists)
docs/                Architecture, product, privacy (exists)
```

## Quality attributes

| Attribute | Target |
| --- | --- |
| Privacy | Data stays on the device unless the user turns on sync. No third-party analytics or advertising SDKs. |
| Offline | Every MVP feature except sync and estimates works without a network; estimates are computed on the server and the last ones are cached ([0022](0022-rhythm-engine-on-server.md)). |
| Explainability | Every estimate and suggestion lists its inputs, missing inputs, and history length. |
| Correctness under retries | Every sync operation is idempotent ([0004](0004-offline-first-idempotent-sync.md)). |
| Battery | Background work is batched with WorkManager; target under 2% battery per day for FlowWave's own work. |
| Time | Every event is stored as UTC plus original time zone and offset ([0002](0002-time-and-missing-data.md)). |

## Assumptions

- The owner's band can be paired with Mi Fitness, and Mi Fitness writes sleep,
  steps, and heart rate to Health Connect on the owner's phone. To be verified
  on the device before phase 2.
- Android 9 (API 28) or newer. Health Connect is built in from Android 14 and
  available as an app on Android 9–13.
- One Android device per person in the MVP; multi-device sync comes later.
- Users accept short self-ratings a few times a day; the rhythm view needs about
  two to three weeks of data.

## Risks

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Zepp Life has no direct Health Connect link, and the Google Fit route ends in 2026 | No wearable data for older bands | Move the band to Mi Fitness; manual sleep logging always works ([0006](0006-health-connect-wearable-gateway.md)). |
| Mi Fitness stops syncing when the system kills it in the background | Gaps in wearable data | Show gaps as missing with reason; onboarding explains battery-optimization settings. |
| Domain rules diverge between TypeScript core and Dart app | Inconsistent estimates or sync bugs | Shared JSON test vectors run in both test suites ([0009](0009-flutter-mobile-app.md)). |
| Google Play policy review for health and usage-access permissions | Release delay | Request only needed permissions, with in-app rationale and a privacy policy that matches the data inventory. |
| Low check-in adherence | Too little data for a rhythm | One-tap check-ins from notifications and a widget; the app works with partial data and says so. |

## Non-goals

- Diagnosing, treating, or monitoring ADHD or any other condition; medication tracking or dosing advice.
- Direct Bluetooth connection to Xiaomi or other wearables.
- Reading app names, window titles, URLs, notifications, messages, or keystrokes.
- Server-side processing as a requirement for any feature.
- iOS, web panel, and Windows agent in the MVP.

## Acceptance criteria

- Every component in the table above has an accepted decision note before its
  implementation starts.
- Each MVP feature in [`mvp-scope.md`](../product/mvp-scope.md) maps to a
  component in this document.
- Every data element in the [data flow](data-flow.md) appears in
  [`data-inventory.md`](../privacy/data-inventory.md) before it is collected.
- Every boundary in [security boundaries](security-boundaries.md) has at least
  one automated test or review checklist item in the phase that implements it.
