-- Reverses 20261130090000_lifestyle_events. Prisma Migrate does not run this
-- file; it is applied with `prisma db execute` or psql, followed by
-- `prisma migrate resolve --rolled-back 20261130090000_lifestyle_events`.
-- scripts/verify-migrations.sh applies it in CI to prove the migration is reversible.
--
-- Rows the earlier schema cannot represent are deleted: meals and exercise
-- without a type, and rest of the types walk and screen_free. Notes and
-- caffeine drinks are dropped.

BEGIN;

DELETE FROM "meal_events" WHERE "meal_type" IS NULL;
DELETE FROM "activity_sessions" WHERE "activity_type" IS NULL;
DELETE FROM "rest_events" WHERE "rest_type" IN ('walk', 'screen_free');

ALTER TABLE "meal_events"
    DROP CONSTRAINT "meal_events_meal_type_present_xor_missing",
    DROP CONSTRAINT "meal_events_note_not_empty",
    DROP COLUMN "meal_type_missing_reason",
    DROP COLUMN "note",
    ALTER COLUMN "meal_type" SET NOT NULL;

ALTER TABLE "caffeine_events"
    DROP CONSTRAINT "caffeine_events_drink_present_xor_missing",
    DROP CONSTRAINT "caffeine_events_note_not_empty",
    DROP COLUMN "drink",
    DROP COLUMN "drink_missing_reason",
    DROP COLUMN "note";

ALTER TABLE "activity_sessions"
    DROP CONSTRAINT "activity_sessions_activity_type_present_xor_missing",
    DROP CONSTRAINT "activity_sessions_note_not_empty",
    DROP COLUMN "activity_type_missing_reason",
    DROP COLUMN "note",
    ALTER COLUMN "activity_type" SET NOT NULL;

ALTER TABLE "rest_events"
    DROP CONSTRAINT "rest_events_note_not_empty",
    DROP COLUMN "note";

ALTER TABLE "focus_sessions"
    DROP CONSTRAINT "focus_sessions_note_not_empty",
    DROP COLUMN "note";

DROP TYPE "caffeine_drink";

-- PostgreSQL cannot drop enum values, so the type is recreated.
ALTER TYPE "rest_type" RENAME TO "rest_type_with_step_7_values";
CREATE TYPE "rest_type" AS ENUM ('short_break', 'nap', 'relaxation', 'outdoor_break', 'other');
ALTER TABLE "rest_events"
    ALTER COLUMN "rest_type" TYPE "rest_type" USING "rest_type"::text::"rest_type";
DROP TYPE "rest_type_with_step_7_values";

COMMIT;
