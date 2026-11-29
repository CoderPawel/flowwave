-- Constraint tests for self check-in form version 2 (roadmap step 6, decision
-- note 0016). Run after `prisma migrate deploy`:
--   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f db/tests/04_self_check_in.test.sql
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

INSERT INTO users (id, home_time_zone) VALUES ('cccccccc-0000-4000-8000-000000000001', 'Europe/Warsaw');

-- Form 2: main values, optional values present or skipped, a note.
INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                       energy_level, focus_level, overload_level,
                       mood_level, sleepiness_missing_reason, stress_missing_reason, note, version)
VALUES ('cccccccc-0000-4000-8000-000000000011', 'cccccccc-0000-4000-8000-000000000001',
        '2026-11-29T08:00:00Z', 'Europe/Warsaw', 60, 2, 7, 5, 3, 4, 'user_skipped', 'user_skipped',
        'Długie spotkanie 😀', 2);

-- Form 1 rows still follow their rules, and existing rows default to form 1.
INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes,
                       self_reported_energy, sleep_duration_missing_reason)
VALUES ('cccccccc-0000-4000-8000-000000000012', 'cccccccc-0000-4000-8000-000000000001',
        '2026-11-29T09:00:00Z', 'Europe/Warsaw', 60, 3, 'not_recorded');
SELECT pg_temp.expect(
    (SELECT form_version = 1 FROM check_ins WHERE id = 'cccccccc-0000-4000-8000-000000000012'),
    'check-ins default to form version 1');

SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes,
                           sleep_duration_missing_reason)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 'not_recorded')
$sql$, '23514'); -- form 1 still needs energy present or missing

-- Unknown form versions are rejected.
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           mood_missing_reason, sleepiness_missing_reason, stress_missing_reason)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 3, 5, 5, 5,
            'user_skipped', 'user_skipped', 'user_skipped')
$sql$, '23514');

-- Form 2 needs all three main values.
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level,
                           mood_missing_reason, sleepiness_missing_reason, stress_missing_reason)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 5, 5,
            'user_skipped', 'user_skipped', 'user_skipped')
$sql$, '23514');

-- Ranges: main values 1–10, optional values 1–5.
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           mood_missing_reason, sleepiness_missing_reason, stress_missing_reason)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 11, 5, 5,
            'user_skipped', 'user_skipped', 'user_skipped')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           mood_missing_reason, sleepiness_missing_reason, stress_missing_reason)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 5, 0, 5,
            'user_skipped', 'user_skipped', 'user_skipped')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           stress_level, mood_missing_reason, sleepiness_missing_reason)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 5, 5, 5,
            6, 'user_skipped', 'user_skipped')
$sql$, '23514');

-- Optional values are present or explicitly missing, never both or neither.
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           sleepiness_missing_reason, stress_missing_reason)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 5, 5, 5,
            'user_skipped', 'user_skipped')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           mood_level, mood_missing_reason, sleepiness_missing_reason, stress_missing_reason)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 5, 5, 5,
            3, 'user_skipped', 'user_skipped', 'user_skipped')
$sql$, '23514');

-- Each form keeps the other form's columns empty.
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           mood_missing_reason, sleepiness_missing_reason, stress_missing_reason,
                           self_reported_energy)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 5, 5, 5,
            'user_skipped', 'user_skipped', 'user_skipped', 3)
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes,
                           self_reported_energy, sleep_duration_missing_reason, note)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 3, 'not_recorded', 'hi')
$sql$, '23514');

-- Notes: at most 280 characters (an emoji counts as one), never empty.
INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                       energy_level, focus_level, overload_level,
                       mood_missing_reason, sleepiness_missing_reason, stress_missing_reason, note)
VALUES ('cccccccc-0000-4000-8000-000000000013', 'cccccccc-0000-4000-8000-000000000001',
        '2026-11-29T10:00:00Z', 'Europe/Warsaw', 60, 2, 5, 5, 5,
        'user_skipped', 'user_skipped', 'user_skipped', repeat('😀', 280));
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           mood_missing_reason, sleepiness_missing_reason, stress_missing_reason, note)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 5, 5, 5,
            'user_skipped', 'user_skipped', 'user_skipped', repeat('a', 281))
$sql$, '22001');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO check_ins (id, user_id, recorded_at_utc, recorded_time_zone, recorded_utc_offset_minutes, form_version,
                           energy_level, focus_level, overload_level,
                           mood_missing_reason, sleepiness_missing_reason, stress_missing_reason, note)
    VALUES (gen_random_uuid(), 'cccccccc-0000-4000-8000-000000000001', now(), 'UTC', 0, 2, 5, 5, 5,
            'user_skipped', 'user_skipped', 'user_skipped', '')
$sql$, '23514');

-- Deleting the account deletes its check-ins, notes included.
DELETE FROM users WHERE id = 'cccccccc-0000-4000-8000-000000000001';
SELECT pg_temp.expect(
    (SELECT count(*) = 0 FROM check_ins WHERE user_id = 'cccccccc-0000-4000-8000-000000000001'),
    'account deletion removes check-ins');

\o
SELECT 'all self check-in tests passed' AS result;

ROLLBACK;
