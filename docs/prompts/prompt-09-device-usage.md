# Prompt 9: Android device usage (verbatim)

Source: the owner's Copilot plan, pasted on 2026-11-30. Kept verbatim so later
steps can refer to the exact wording. How it was implemented, and where it was
adapted to the project rules, is in [roadmap step 9](../roadmap.md) and
decision [0019](../architecture/0019-device-usage-aggregation.md).

```text
Prompt 9: użycie urządzenia na Androidzie

Implement privacy-preserving Android application usage aggregation.

Use Android UsageStatsManager through a Kotlin platform channel.

Collect only after explicit consent:
- app package identifier locally
- locally mapped app category
- total active minutes per 30-minute bucket
- number of app switches per 30-minute bucket
- phone unlock count where a reliable permitted API exists
- total screen-active duration

Never collect:
- URLs
- page titles
- window titles
- notification contents
- messages
- files
- typed text
- screenshots
- clipboard
- accessibility service data

Privacy requirement:
Before upload, convert package identifiers into broad categories:
- work
- communication
- social
- video
- games
- browser
- productivity
- health
- navigation
- other

Upload category aggregates, not raw application names.

Implement:
- usage access permission education screen
- Android settings deep link
- consent withdrawal
- local aggregation
- 30-minute buckets
- battery-conscious background job
- WorkManager scheduling
- missing-permission state
- tests for aggregation and category mapping
```
