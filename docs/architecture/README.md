# Architecture

## Overview documents

- [System overview](system-overview.md): components, vocabulary, quality attributes
- [Data flow](data-flow.md): what is collected, where it is stored, how it syncs
- [Security boundaries](security-boundaries.md): trust zones, controls, threats

## Decision notes

Write a short note here **before** changing architecture (new package, new
dependency, storage model change, sync protocol change, new external data
source). Number notes sequentially and never rewrite an accepted note; supersede
it with a new one instead.

| # | Title | Status |
| --- | --- | --- |
| [0001](0001-monorepo-and-shared-core.md) | Monorepo with a dependency-free shared core | Accepted |
| [0002](0002-time-and-missing-data.md) | Zoned UTC timestamps and explicit missing data | Accepted |
| [0003](0003-privacy-and-consent.md) | Data minimization and append-only consent | Accepted |
| [0004](0004-offline-first-idempotent-sync.md) | Offline-first storage with idempotent sync operations | Accepted; refined for whole-record entities by 0016 and for batches, dead letter and background sync by 0021 |
| [0005](0005-android-first-native-kotlin.md) | Android first, with a native Kotlin app | Superseded by 0009 |
| [0006](0006-health-connect-wearable-gateway.md) | Health Connect as the only wearable gateway | Accepted; scopes and import refined by 0018 |
| [0007](0007-android-offline-first-storage.md) | Android offline-first storage and background work | Partly superseded by 0009 |
| [0008](0008-nestjs-sync-api.md) | NestJS for the sync API | Accepted; database access superseded by 0010, export endpoint by 0014 |
| [0009](0009-flutter-mobile-app.md) | Flutter mobile app | Accepted; database encryption refined by 0015 |
| [0010](0010-prisma-schema-and-data-access.md) | Prisma for the schema and data access | Accepted |
| [0011](0011-monorepo-layout-and-tooling.md) | Monorepo layout and tooling | Accepted; CI caching refined by 0020 |
| [0012](0012-data-model.md) | Data model | Accepted; event tables adapted by 0016 and 0017, usage categories by 0019 |
| [0013](0013-authentication-and-sessions.md) | Authentication and sessions | Accepted |
| [0014](0014-consent-types-export-and-deletion.md) | Consent types, data export, and account deletion | Accepted |
| [0015](0015-flutter-app-architecture.md) | Flutter app architecture | Accepted; sync refined by 0021 |
| [0016](0016-self-check-in.md) | Self check-in | Accepted; versioned write shared with 0017 |
| [0017](0017-lifestyle-events.md) | Lifestyle events | Accepted; sleep type added by 0018 |
| [0018](0018-health-connect-import.md) | Health Connect import | Accepted |
| [0019](0019-device-usage-aggregation.md) | Device usage aggregation | Accepted |
| [0020](0020-ci-dependency-caching.md) | CI dependency caching and retries | Accepted |
| [0021](0021-offline-first-synchronization.md) | Offline-first synchronization: batches, jitter, dead letter, network awareness, background sync | Accepted |
| [0022](0022-rhythm-engine-on-server.md) | Rhythm engine runs on the server, with its own consent | Accepted; integration timing refined by 0023 |
| [0023](0023-rhythm-engine-v1.md) | Rhythm engine version 1 | Accepted |

## Template

```markdown
# NNNN. Title

- Status: Proposed | Accepted | Superseded by NNNN
- Date: YYYY-MM-DD

## Context
What problem or constraint forces a decision?

## Decision
What we will do.

## Consequences
What becomes easier, harder, or riskier. New dependencies and why they are required.
```
