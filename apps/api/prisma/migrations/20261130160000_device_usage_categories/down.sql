-- Reverses 20261130160000_device_usage_categories. Prisma Migrate does not run
-- this file; it is applied with `prisma db execute` or psql, followed by
-- `prisma migrate resolve --rolled-back 20261130160000_device_usage_categories`.
-- scripts/verify-migrations.sh applies it in CI to prove the migration is reversible.
--
-- Video and browser time go back to the entertainment and information
-- columns; work, health and navigation time is added to other.

BEGIN;

ALTER TABLE "device_usage_buckets"
    DROP CONSTRAINT "device_usage_buckets_present_xor_missing",
    DROP CONSTRAINT "device_usage_buckets_ranges";

UPDATE "device_usage_buckets"
SET "other_seconds" = "other_seconds" + "work_seconds" + "health_seconds" + "navigation_seconds"
WHERE "missing_reason" IS NULL;

ALTER TABLE "device_usage_buckets"
    DROP COLUMN "work_seconds",
    DROP COLUMN "health_seconds",
    DROP COLUMN "navigation_seconds";
ALTER TABLE "device_usage_buckets" RENAME COLUMN "video_seconds" TO "entertainment_seconds";
ALTER TABLE "device_usage_buckets" RENAME COLUMN "browser_seconds" TO "information_seconds";

ALTER TABLE "device_usage_buckets"
    ADD CONSTRAINT "device_usage_buckets_present_xor_missing" CHECK (
        ("missing_reason" IS NOT NULL
            AND "screen_on_seconds" IS NULL AND "unlock_count" IS NULL AND "app_switch_count" IS NULL
            AND "productivity_seconds" IS NULL AND "communication_seconds" IS NULL AND "social_seconds" IS NULL
            AND "entertainment_seconds" IS NULL AND "games_seconds" IS NULL AND "information_seconds" IS NULL
            AND "other_seconds" IS NULL)
        OR ("missing_reason" IS NULL
            AND "screen_on_seconds" IS NOT NULL AND "unlock_count" IS NOT NULL AND "app_switch_count" IS NOT NULL
            AND "productivity_seconds" IS NOT NULL AND "communication_seconds" IS NOT NULL AND "social_seconds" IS NOT NULL
            AND "entertainment_seconds" IS NOT NULL AND "games_seconds" IS NOT NULL AND "information_seconds" IS NOT NULL
            AND "other_seconds" IS NOT NULL)
    ),
    ADD CONSTRAINT "device_usage_buckets_ranges" CHECK (
        "missing_reason" IS NOT NULL
        OR ("screen_on_seconds" BETWEEN 0 AND 1800
            AND "unlock_count" BETWEEN 0 AND 1800
            AND "app_switch_count" BETWEEN 0 AND 1800
            AND "productivity_seconds" BETWEEN 0 AND 1800
            AND "communication_seconds" BETWEEN 0 AND 1800
            AND "social_seconds" BETWEEN 0 AND 1800
            AND "entertainment_seconds" BETWEEN 0 AND 1800
            AND "games_seconds" BETWEEN 0 AND 1800
            AND "information_seconds" BETWEEN 0 AND 1800
            AND "other_seconds" BETWEEN 0 AND 1800
            AND "productivity_seconds" + "communication_seconds" + "social_seconds" + "entertainment_seconds"
                + "games_seconds" + "information_seconds" + "other_seconds" <= "screen_on_seconds")
    );

COMMIT;
