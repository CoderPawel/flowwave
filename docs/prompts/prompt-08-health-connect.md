# Prompt 8: Health Connect (verbatim)

Source: the owner's Copilot plan, pasted on 2026-11-30. Kept verbatim so later
steps can refer to the exact wording. How it was implemented, and where it was
adapted to the project rules, is in [roadmap step 8](../roadmap.md) and
decision [0018](../architecture/0018-health-connect-import.md).

```text
Prompt 8: Health Connect

Implement Google Health Connect integration for the Android FlowWave application.

Use the current official Android Health Connect APIs.
If the Flutter package lacks a required capability, implement a minimal Kotlin platform channel rather than replacing the application architecture.

Read-only data types for MVP:
- Steps
- Heart rate
- Resting heart rate
- Sleep sessions and available sleep stages
- Exercise sessions
- Active calories
- Total calories only when source semantics are clear
- Distance
- HRV only when available
- Oxygen saturation only when available

Requirements:
- availability check
- Health Connect installation/update flow
- granular permission request
- permission rationale
- permission revocation handling
- background read permission when supported
- historical data permission when required
- incremental synchronization using changes tokens/checkpoints
- aggregate cumulative data such as steps
- preserve data origin/source
- avoid duplicates from multiple providers
- local persistence before backend upload
- retry queue
- display last successful sync
- display available and unavailable metrics
- never convert missing values to zero
- user-triggered resync
- diagnostic screen without exposing sensitive values in logs

Create unit tests using fake Health Connect records and integration boundaries.
Document physical-device testing steps with Mi Fitness or Zepp Life.
```
