-- Health Connect import (roadmap step 8, decision note 0018).

-- AlterTable
ALTER TABLE "health_samples" ADD COLUMN     "data_origins" VARCHAR(150)[] DEFAULT ARRAY[]::VARCHAR(150)[];

-- AlterTable
ALTER TABLE "sleep_sessions" ADD COLUMN     "note" VARCHAR(280);

-- Constraints Prisma cannot express ------------------------------------------

-- Aggregated buckets list the apps Health Connect combined; other rows list none.
ALTER TABLE "health_samples"
    ADD CONSTRAINT "health_samples_data_origins_valid" CHECK (
        "data_origins" IS NOT NULL
        AND cardinality("data_origins") <= 20
        AND array_position("data_origins", NULL) IS NULL
    ),
    ADD CONSTRAINT "health_samples_data_origins_only_for_buckets" CHECK (
        cardinality("data_origins") = 0 OR "source_record_id" IS NULL
    );

-- Resting heart rate is a single measurement, so its end may equal its start.
ALTER TABLE "health_samples"
    DROP CONSTRAINT "health_samples_interval_per_metric",
    ADD CONSTRAINT "health_samples_interval_per_metric" CHECK (
        ("metric" = 'steps' AND "end_at_utc" - "start_at_utc" = interval '1 hour')
        OR ("metric" = 'heart_rate' AND "end_at_utc" - "start_at_utc" = interval '5 minutes')
        OR ("metric" = 'resting_heart_rate' AND "end_at_utc" >= "start_at_utc"
            AND "end_at_utc" - "start_at_utc" <= interval '1 day')
    );

-- Health Connect gains the exercise_sessions consent scope.
ALTER TABLE "consent_decisions"
    DROP CONSTRAINT "consent_decisions_scopes_match_state",
    ADD CONSTRAINT "consent_decisions_scopes_match_state" CHECK (
        ("consent_type" = 'health_data' AND "state" = 'granted' AND cardinality("scopes") > 0
            AND "scopes" <@ ARRAY['sleep_duration', 'steps', 'heart_rate', 'resting_heart_rate', 'exercise_sessions']::text[])
        OR ("state" = 'revoked' AND cardinality("scopes") = 0)
        OR ("consent_type" <> 'health_data' AND cardinality("scopes") = 0)
    );

-- Manual sleep entries (life event type `sleep`) may carry a note.
ALTER TABLE "sleep_sessions"
    ADD CONSTRAINT "sleep_sessions_note_not_empty" CHECK (char_length("note") > 0);
