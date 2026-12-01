-- Device usage categories (roadmap step 9, decision note 0019): the prompt's
-- ten categories replace the seven of 0012. Video and browser keep the values
-- of the columns they replace; work, health and navigation start at zero for
-- buckets measured before, whose time stayed in their other categories.

ALTER TABLE "device_usage_buckets"
    DROP CONSTRAINT "device_usage_buckets_present_xor_missing",
    DROP CONSTRAINT "device_usage_buckets_ranges";

ALTER TABLE "device_usage_buckets" RENAME COLUMN "entertainment_seconds" TO "video_seconds";
ALTER TABLE "device_usage_buckets" RENAME COLUMN "information_seconds" TO "browser_seconds";
ALTER TABLE "device_usage_buckets"
    ADD COLUMN "work_seconds" INTEGER,
    ADD COLUMN "health_seconds" INTEGER,
    ADD COLUMN "navigation_seconds" INTEGER;

UPDATE "device_usage_buckets"
SET "work_seconds" = 0, "health_seconds" = 0, "navigation_seconds" = 0
WHERE "missing_reason" IS NULL;

ALTER TABLE "device_usage_buckets"
    ADD CONSTRAINT "device_usage_buckets_present_xor_missing" CHECK (
        ("missing_reason" IS NOT NULL
            AND "screen_on_seconds" IS NULL AND "unlock_count" IS NULL AND "app_switch_count" IS NULL
            AND "work_seconds" IS NULL AND "communication_seconds" IS NULL AND "social_seconds" IS NULL
            AND "video_seconds" IS NULL AND "games_seconds" IS NULL AND "browser_seconds" IS NULL
            AND "productivity_seconds" IS NULL AND "health_seconds" IS NULL AND "navigation_seconds" IS NULL
            AND "other_seconds" IS NULL)
        OR ("missing_reason" IS NULL
            AND "screen_on_seconds" IS NOT NULL AND "unlock_count" IS NOT NULL AND "app_switch_count" IS NOT NULL
            AND "work_seconds" IS NOT NULL AND "communication_seconds" IS NOT NULL AND "social_seconds" IS NOT NULL
            AND "video_seconds" IS NOT NULL AND "games_seconds" IS NOT NULL AND "browser_seconds" IS NOT NULL
            AND "productivity_seconds" IS NOT NULL AND "health_seconds" IS NOT NULL AND "navigation_seconds" IS NOT NULL
            AND "other_seconds" IS NOT NULL)
    ),
    ADD CONSTRAINT "device_usage_buckets_ranges" CHECK (
        "missing_reason" IS NOT NULL
        OR ("screen_on_seconds" BETWEEN 0 AND 1800
            AND "unlock_count" BETWEEN 0 AND 1800
            AND "app_switch_count" BETWEEN 0 AND 1800
            AND "work_seconds" BETWEEN 0 AND 1800
            AND "communication_seconds" BETWEEN 0 AND 1800
            AND "social_seconds" BETWEEN 0 AND 1800
            AND "video_seconds" BETWEEN 0 AND 1800
            AND "games_seconds" BETWEEN 0 AND 1800
            AND "browser_seconds" BETWEEN 0 AND 1800
            AND "productivity_seconds" BETWEEN 0 AND 1800
            AND "health_seconds" BETWEEN 0 AND 1800
            AND "navigation_seconds" BETWEEN 0 AND 1800
            AND "other_seconds" BETWEEN 0 AND 1800
            AND "work_seconds" + "communication_seconds" + "social_seconds" + "video_seconds" + "games_seconds"
                + "browser_seconds" + "productivity_seconds" + "health_seconds" + "navigation_seconds"
                + "other_seconds" <= "screen_on_seconds")
    );
