-- Reverses 20261130130000_health_connect_import. Prisma Migrate does not run
-- this file; it is applied with `prisma db execute` or psql, followed by
-- `prisma migrate resolve --rolled-back 20261130130000_health_connect_import`.
-- scripts/verify-migrations.sh applies it in CI to prove the migration is reversible.
--
-- Rows the earlier schema cannot represent are deleted: resting heart rates
-- stored as a single instant, and consent decisions that grant the
-- exercise_sessions scope (with the exercise sessions imported under it).
-- Data origins and sleep notes are dropped.

BEGIN;

DELETE FROM "health_samples" WHERE "metric" = 'resting_heart_rate' AND "end_at_utc" = "start_at_utc";
DELETE FROM "activity_sessions" WHERE "data_source_id" IN (
    SELECT "id" FROM "health_data_sources" WHERE "kind" = 'health_connect');
DELETE FROM "consent_decisions" WHERE 'exercise_sessions' = ANY ("scopes");

ALTER TABLE "consent_decisions"
    DROP CONSTRAINT "consent_decisions_scopes_match_state",
    ADD CONSTRAINT "consent_decisions_scopes_match_state" CHECK (
        ("consent_type" = 'health_data' AND "state" = 'granted' AND cardinality("scopes") > 0
            AND "scopes" <@ ARRAY['sleep_duration', 'steps', 'heart_rate', 'resting_heart_rate']::text[])
        OR ("state" = 'revoked' AND cardinality("scopes") = 0)
        OR ("consent_type" <> 'health_data' AND cardinality("scopes") = 0)
    );

ALTER TABLE "health_samples"
    DROP CONSTRAINT "health_samples_interval_per_metric",
    ADD CONSTRAINT "health_samples_interval_per_metric" CHECK (
        ("metric" = 'steps' AND "end_at_utc" - "start_at_utc" = interval '1 hour')
        OR ("metric" = 'heart_rate' AND "end_at_utc" - "start_at_utc" = interval '5 minutes')
        OR ("metric" = 'resting_heart_rate' AND "end_at_utc" > "start_at_utc"
            AND "end_at_utc" - "start_at_utc" <= interval '1 day')
    ),
    DROP CONSTRAINT "health_samples_data_origins_valid",
    DROP CONSTRAINT "health_samples_data_origins_only_for_buckets",
    DROP COLUMN "data_origins";

ALTER TABLE "sleep_sessions"
    DROP CONSTRAINT "sleep_sessions_note_not_empty",
    DROP COLUMN "note";

COMMIT;
