-- Reverses 20261129090000_self_check_in. Prisma Migrate does not run this
-- file; it is applied with `prisma db execute` or psql, followed by
-- `prisma migrate resolve --rolled-back 20261129090000_self_check_in`.
-- scripts/verify-migrations.sh applies it in CI to prove the migration is reversible.
--
-- Check-ins of form version 2 cannot be represented by the earlier schema and
-- are deleted.

BEGIN;

DELETE FROM "check_ins" WHERE "form_version" <> 1;

ALTER TABLE "check_ins"
    DROP CONSTRAINT "check_ins_form_version_known",
    DROP CONSTRAINT "check_ins_energy_present_xor_missing",
    DROP CONSTRAINT "check_ins_sleep_present_xor_missing",
    DROP CONSTRAINT "check_ins_v1_has_no_v2_values",
    DROP CONSTRAINT "check_ins_v2_has_no_v1_values",
    DROP CONSTRAINT "check_ins_v2_main_values_present",
    DROP CONSTRAINT "check_ins_energy_level_range",
    DROP CONSTRAINT "check_ins_focus_level_range",
    DROP CONSTRAINT "check_ins_overload_level_range",
    DROP CONSTRAINT "check_ins_mood_level_range",
    DROP CONSTRAINT "check_ins_sleepiness_level_range",
    DROP CONSTRAINT "check_ins_stress_level_range",
    DROP CONSTRAINT "check_ins_mood_present_xor_missing",
    DROP CONSTRAINT "check_ins_sleepiness_present_xor_missing",
    DROP CONSTRAINT "check_ins_stress_present_xor_missing",
    DROP CONSTRAINT "check_ins_note_not_empty";

ALTER TABLE "check_ins"
    DROP COLUMN "energy_level",
    DROP COLUMN "focus_level",
    DROP COLUMN "form_version",
    DROP COLUMN "mood_level",
    DROP COLUMN "mood_missing_reason",
    DROP COLUMN "note",
    DROP COLUMN "overload_level",
    DROP COLUMN "sleepiness_level",
    DROP COLUMN "sleepiness_missing_reason",
    DROP COLUMN "stress_level",
    DROP COLUMN "stress_missing_reason";

ALTER TABLE "check_ins"
    ADD CONSTRAINT "check_ins_energy_present_xor_missing" CHECK (
        ("self_reported_energy" IS NULL) <> ("self_reported_energy_missing_reason" IS NULL)
    ),
    ADD CONSTRAINT "check_ins_sleep_present_xor_missing" CHECK (
        ("sleep_duration_minutes" IS NULL) <> ("sleep_duration_missing_reason" IS NULL)
    );

COMMIT;
