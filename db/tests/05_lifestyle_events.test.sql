-- Constraint tests for lifestyle events (roadmap step 7, decision note 0017).
-- Run after `prisma migrate deploy`:
--   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f db/tests/05_lifestyle_events.test.sql
-- Everything runs in a transaction that is rolled back, so no data is left behind.

\o /dev/null

BEGIN;

CREATE FUNCTION pg_temp.expect_failure(statement text, expected_sqlstate text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        EXECUTE statement;
    EXCEPTION WHEN OTHERS THEN
        IF SQLSTATE <> expected_sqlstate THEN
            RAISE EXCEPTION 'Expected SQLSTATE % but got % (%) for: %', expected_sqlstate, SQLSTATE, SQLERRM, statement;
        END IF;
        RETURN;
    END;
    RAISE EXCEPTION 'Expected failure (SQLSTATE %) but statement succeeded: %', expected_sqlstate, statement;
END;
$$;

CREATE FUNCTION pg_temp.expect(condition boolean, description text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    IF condition IS DISTINCT FROM true THEN
        RAISE EXCEPTION 'Expectation failed: %', description;
    END IF;
END;
$$;

INSERT INTO users (id, home_time_zone) VALUES ('dddddddd-0000-4000-8000-000000000001', 'Europe/Warsaw');
INSERT INTO health_data_sources (id, user_id, kind, source_key)
VALUES ('dddddddd-0000-4000-8000-0000000000a1', 'dddddddd-0000-4000-8000-000000000001', 'manual_entry', 'manual_entry');

-- Meals: a step 7 meal has a size and no meal type, recorded as not asked.
INSERT INTO meal_events (user_id, eaten_at_utc, eaten_time_zone, eaten_utc_offset_minutes,
                         meal_type_missing_reason, size, note)
VALUES ('dddddddd-0000-4000-8000-000000000001', '2026-11-30T11:30:00Z', 'Europe/Warsaw', 60,
        'not_recorded', 'large', 'Po obiedzie');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO meal_events (user_id, eaten_at_utc, eaten_time_zone, eaten_utc_offset_minutes, size)
    VALUES ('dddddddd-0000-4000-8000-000000000001', now(), 'UTC', 0, 'small')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO meal_events (user_id, eaten_at_utc, eaten_time_zone, eaten_utc_offset_minutes,
                             meal_type, meal_type_missing_reason, size)
    VALUES ('dddddddd-0000-4000-8000-000000000001', now(), 'UTC', 0, 'lunch', 'not_recorded', 'small')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO meal_events (user_id, eaten_at_utc, eaten_time_zone, eaten_utc_offset_minutes,
                             meal_type_missing_reason, size, note)
    VALUES ('dddddddd-0000-4000-8000-000000000001', now(), 'UTC', 0, 'not_recorded', 'small', '')
$sql$, '23514');

-- Caffeine: a drink, an amount or the reason it is missing.
INSERT INTO caffeine_events (user_id, consumed_at_utc, consumed_time_zone, consumed_utc_offset_minutes,
                             drink, amount_missing_reason)
VALUES ('dddddddd-0000-4000-8000-000000000001', '2026-11-30T08:00:00Z', 'Europe/Warsaw', 60,
        'energy_drink', 'user_skipped');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO caffeine_events (user_id, consumed_at_utc, consumed_time_zone, consumed_utc_offset_minutes, amount)
    VALUES ('dddddddd-0000-4000-8000-000000000001', now(), 'UTC', 0, 'small')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO caffeine_events (user_id, consumed_at_utc, consumed_time_zone, consumed_utc_offset_minutes,
                                 drink, amount)
    VALUES ('dddddddd-0000-4000-8000-000000000001', now(), 'UTC', 0, 'mate', 'small')
$sql$, '22P02');

-- Exercise entered by hand: no activity type, recorded as not asked.
INSERT INTO activity_sessions (user_id, data_source_id, activity_type_missing_reason, intensity,
                               start_at_utc, start_time_zone, start_utc_offset_minutes,
                               end_at_utc, end_time_zone, end_utc_offset_minutes,
                               source_updated_at_utc, idempotency_key, note)
VALUES ('dddddddd-0000-4000-8000-000000000001', 'dddddddd-0000-4000-8000-0000000000a1', 'not_recorded', 'hard',
        '2026-11-30T07:00:00Z', 'Europe/Warsaw', 60, '2026-11-30T07:45:00Z', 'Europe/Warsaw', 60,
        now(), 'manual_entry:dddddddd-0000-4000-8000-0000000000e1', 'Rower');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO activity_sessions (user_id, data_source_id, intensity,
                                   start_at_utc, start_time_zone, start_utc_offset_minutes,
                                   end_at_utc, end_time_zone, end_utc_offset_minutes,
                                   source_updated_at_utc, idempotency_key)
    VALUES ('dddddddd-0000-4000-8000-000000000001', 'dddddddd-0000-4000-8000-0000000000a1', 'light',
            '2026-11-30T07:00:00Z', 'UTC', 0, '2026-11-30T07:30:00Z', 'UTC', 0, now(), 'manual_entry:no-type')
$sql$, '23514');

-- Rest: the two step 7 types, and the older ones still valid.
INSERT INTO rest_events (user_id, rest_type, start_at_utc, start_time_zone, start_utc_offset_minutes,
                         end_at_utc, end_time_zone, end_utc_offset_minutes)
VALUES ('dddddddd-0000-4000-8000-000000000001', 'walk', '2026-11-30T12:00:00Z', 'Europe/Warsaw', 60,
        '2026-11-30T12:20:00Z', 'Europe/Warsaw', 60),
       ('dddddddd-0000-4000-8000-000000000001', 'screen_free', '2026-11-30T13:00:00Z', 'Europe/Warsaw', 60,
        '2026-11-30T13:15:00Z', 'Europe/Warsaw', 60),
       ('dddddddd-0000-4000-8000-000000000001', 'relaxation', '2026-11-30T14:00:00Z', 'Europe/Warsaw', 60,
        '2026-11-30T14:15:00Z', 'Europe/Warsaw', 60);
SELECT pg_temp.expect_failure($sql$
    INSERT INTO rest_events (user_id, rest_type, start_at_utc, start_time_zone, start_utc_offset_minutes, note)
    VALUES ('dddddddd-0000-4000-8000-000000000001', 'nap', now(), 'UTC', 0, '')
$sql$, '23514');

-- Focus: stopped by the user, completed, self-rating not asked.
INSERT INTO focus_sessions (user_id, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes, outcome,
                            self_rated_focus_missing_reason, note)
VALUES ('dddddddd-0000-4000-8000-000000000001', '2026-11-30T09:00:00Z', 'Europe/Warsaw', 60,
        '2026-11-30T09:50:00Z', 'Europe/Warsaw', 60, 'completed', 'not_recorded', 'Raport');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO focus_sessions (user_id, start_at_utc, start_time_zone, start_utc_offset_minutes, note)
    VALUES ('dddddddd-0000-4000-8000-000000000001', now(), 'UTC', 0, '')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO focus_sessions (user_id, start_at_utc, start_time_zone, start_utc_offset_minutes, note)
    VALUES ('dddddddd-0000-4000-8000-000000000001', now(), 'UTC', 0, repeat('x', 281))
$sql$, '22001');

-- Deleting the account removes every event, including the manual data source.
DELETE FROM users WHERE id = 'dddddddd-0000-4000-8000-000000000001';
SELECT pg_temp.expect(
    (SELECT count(*) = 0 FROM (
        SELECT user_id FROM meal_events UNION ALL SELECT user_id FROM caffeine_events
        UNION ALL SELECT user_id FROM activity_sessions UNION ALL SELECT user_id FROM rest_events
        UNION ALL SELECT user_id FROM focus_sessions UNION ALL SELECT user_id FROM health_data_sources
    ) AS rows WHERE user_id = 'dddddddd-0000-4000-8000-000000000001'),
    'account deletion removes lifestyle events');

\o
SELECT 'all lifestyle event tests passed' AS result;

ROLLBACK;
