# Prompt 6: self check-in (verbatim)

Source: the owner's Copilot plan, pasted on 2026-11-29. Kept verbatim so later
steps can refer to the exact wording. How it was implemented, and where it was
adapted to the project rules, is in [roadmap step 6](../roadmap.md) and
decision [0016](../architecture/0016-self-check-in.md).

```text
Prompt 6: check-in

Implement the FlowWave self check-in feature.

The primary check-in must take no more than 8 seconds.

Required values:
- energy: integer 1-10
- focus: integer 1-10
- overload: integer 1-10

Optional values:
- mood: integer 1-5
- sleepiness: integer 1-5
- stress: integer 1-5
- note: maximum 280 characters

Requirements:
- one-tap access from dashboard
- large touch targets
- save offline first
- visible success feedback
- edit within 15 minutes
- local notification deep link
- timezone captured
- queued backend synchronization
- duplicate protection
- accessible Polish labels

Create:
- Flutter UI
- local Drift tables
- repository
- API endpoint
- Prisma persistence
- validation
- tests for offline save, retry and duplicate submissions
```
