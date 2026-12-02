# Prompt 10: synchronization (verbatim)

Source: the owner's Copilot plan, pasted on 2026-12-02. Kept verbatim so later
steps can refer to the exact wording. How it was implemented, and where it was
adapted to the project rules, is in [roadmap step 10](../roadmap.md) and
decision [0021](../architecture/0021-offline-first-synchronization.md).

```text
Prompt 10: synchronizacja

Implement reliable offline-first synchronization between the FlowWave mobile app and backend.

Requirements:
- local outbox pattern
- unique idempotency keys
- exponential backoff with jitter
- batch uploads
- network status awareness
- retry after application restart
- dead-letter state after configurable failures
- manual retry
- sync status per data category
- conflict rules documented
- backend idempotency
- no sensitive values in application logs
- compression for larger health batches
- maximum batch size configuration

Create a synchronization state-machine diagram and tests for:
- network loss
- process termination
- duplicate request
- partial batch failure
- token expiration
- permission withdrawal during synchronization
```
