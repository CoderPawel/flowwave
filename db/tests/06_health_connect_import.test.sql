-- Constraint tests for the Health Connect import (roadmap step 8, decision note 0018).
-- Run after `prisma migrate deploy`:
--   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f db/tests/06_health_connect_import.test.sql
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

INSERT INTO users (id, home_time_zone) VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'Europe/Warsaw');
INSERT INTO health_data_sources (id, user_id, kind, source_key, provider_package) VALUES
    ('eeeeeeee-0000-4000-8000-0000000000a1', 'eeeeeeee-0000-4000-8000-000000000001', 'health_connect', 'health_connect:aggregate', NULL),
    ('eeeeeeee-0000-4000-8000-0000000000a2', 'eeeeeeee-0000-4000-8000-000000000001', 'health_connect', 'health_connect:com.xiaomi.wearable', 'com.xiaomi.wearable'),
    ('eeeeeeee-0000-4000-8000-0000000000a3', 'eeeeeeee-0000-4000-8000-000000000001', 'manual_entry', 'manual_entry', NULL);

-- The exercise_sessions scope can be granted; unknown scopes still cannot.
INSERT INTO consent_decisions (user_id, consent_type, source_id, state, scopes, policy_version,
                               decided_at_utc, decided_time_zone, decided_utc_offset_minutes)
VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'health_data', 'health_connect', 'granted',
        ARRAY['exercise_sessions', 'steps'], '2026-11-30', '2026-11-30T08:00:00Z', 'Europe/Warsaw', 60);
SELECT pg_temp.expect_failure($sql$
    INSERT INTO consent_decisions (user_id, consent_type, source_id, state, scopes, policy_version,
                                   decided_at_utc, decided_time_zone, decided_utc_offset_minutes)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'health_data', 'health_connect', 'granted',
            ARRAY['active_calories'], '2026-11-30', '2026-11-30T08:01:00Z', 'Europe/Warsaw', 60)
$sql$, '23514');

-- An aggregated steps bucket keeps the apps Health Connect combined.
INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                            value, data_origins, source_updated_at_utc, idempotency_key)
VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a1', 'steps', 'count', '2026-11-30T08:00:00Z', 'Europe/Warsaw', 60, '2026-11-30T09:00:00Z', 'Europe/Warsaw', 60,
        1234, ARRAY['android', 'com.xiaomi.wearable'], now(), 'hc:steps:2026-11-30T08:00:00.000Z');
SELECT pg_temp.expect(
    (SELECT data_origins FROM health_samples WHERE idempotency_key = 'hc:steps:2026-11-30T08:00:00.000Z')
        = ARRAY['android', 'com.xiaomi.wearable']::varchar[],
    'data origins are stored');

-- Rows without origins get an empty list, never NULL.
INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                            value, min_value, max_value, sample_count, source_updated_at_utc, idempotency_key)
VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a1', 'heart_rate', 'beats_per_minute', '2026-11-30T08:05:00Z', 'UTC', 0, '2026-11-30T08:10:00Z', 'UTC', 0,
        66.5, 61, 74, 5, now(), 'hc:heart_rate:2026-11-30T08:05:00.000Z');
SELECT pg_temp.expect(
    (SELECT cardinality(data_origins) FROM health_samples WHERE idempotency_key = 'hc:heart_rate:2026-11-30T08:05:00.000Z') = 0,
    'data origins default to an empty list');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                                value, data_origins, source_updated_at_utc, idempotency_key)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a1', 'steps', 'count', '2026-11-30T09:00:00Z', 'UTC', 0, '2026-11-30T10:00:00Z', 'UTC', 0,
            10, NULL, now(), 'origins-null')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                                value, data_origins, source_updated_at_utc, idempotency_key)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a1', 'steps', 'count', '2026-11-30T09:00:00Z', 'UTC', 0, '2026-11-30T10:00:00Z', 'UTC', 0,
            10, ARRAY['com.a', NULL], now(), 'origins-with-null')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                                value, data_origins, source_updated_at_utc, idempotency_key)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a1', 'steps', 'count', '2026-11-30T09:00:00Z', 'UTC', 0, '2026-11-30T10:00:00Z', 'UTC', 0,
            10, (SELECT array_agg('com.app' || n) FROM generate_series(1, 21) n), now(), 'too-many-origins')
$sql$, '23514');
-- A record from one app has a record ID and no origin list.
SELECT pg_temp.expect_failure($sql$
    INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                                value, data_origins, source_record_id, source_updated_at_utc, idempotency_key)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a2', 'resting_heart_rate', 'beats_per_minute', '2026-11-30T06:30:00Z', 'UTC', 0, '2026-11-30T06:30:00Z', 'UTC', 0,
            56, ARRAY['com.xiaomi.wearable'], 'rhr-1', now(), 'origins-on-record')
$sql$, '23514');

-- Resting heart rate is a single measurement: its end may equal its start.
INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                            value, source_record_id, source_updated_at_utc, idempotency_key)
VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a2', 'resting_heart_rate', 'beats_per_minute', '2026-11-30T06:30:00Z', 'Europe/Warsaw', 60, '2026-11-30T06:30:00Z', 'Europe/Warsaw', 60,
        56, 'rhr-1', now(), 'hc:resting_heart_rate:rhr-1');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                                value, source_record_id, source_updated_at_utc, idempotency_key)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a2', 'resting_heart_rate', 'beats_per_minute', '2026-11-30T06:30:00Z', 'UTC', 0, '2026-11-30T06:29:00Z', 'UTC', 0,
            56, 'rhr-2', now(), 'end-before-start')
$sql$, '23514');
-- Steps and heart rate keep their fixed windows.
SELECT pg_temp.expect_failure($sql$
    INSERT INTO health_samples (user_id, data_source_id, metric, unit, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes,
                                value, source_updated_at_utc, idempotency_key)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a1', 'steps', 'count', '2026-11-30T10:00:00Z', 'UTC', 0, '2026-11-30T10:00:00Z', 'UTC', 0,
            10, now(), 'steps-instant')
$sql$, '23514');

-- A manual night has no stages (not recorded) and may have a note.
INSERT INTO sleep_sessions (user_id, data_source_id, start_at_utc, start_time_zone, start_utc_offset_minutes,
                            end_at_utc, end_time_zone, end_utc_offset_minutes, stages_missing_reason, note,
                            source_updated_at_utc, idempotency_key)
VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a3', '2026-11-29T22:15:00Z', 'Europe/Warsaw', 60, '2026-11-30T06:00:00Z', 'Europe/Warsaw', 60,
        'not_recorded', 'Obudziłem się dwa razy', now(), 'manual_entry:11111111-1111-4111-8111-111111111111');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO sleep_sessions (user_id, data_source_id, start_at_utc, start_time_zone, start_utc_offset_minutes,
                                end_at_utc, end_time_zone, end_utc_offset_minutes, stages_missing_reason, note,
                                source_updated_at_utc, idempotency_key)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a3', '2026-11-28T22:15:00Z', 'UTC', 0, '2026-11-29T06:00:00Z', 'UTC', 0,
            'not_recorded', '', now(), 'empty-note')
$sql$, '23514');
SELECT pg_temp.expect_failure($sql$
    INSERT INTO sleep_sessions (user_id, data_source_id, start_at_utc, start_time_zone, start_utc_offset_minutes,
                                end_at_utc, end_time_zone, end_utc_offset_minutes, stages_missing_reason, note,
                                source_updated_at_utc, idempotency_key)
    VALUES ('eeeeeeee-0000-4000-8000-000000000001', 'eeeeeeee-0000-4000-8000-0000000000a3', '2026-11-28T22:15:00Z', 'UTC', 0, '2026-11-29T06:00:00Z', 'UTC', 0,
            'not_recorded', repeat('z', 281), now(), 'long-note')
$sql$, '22001');

\o
SELECT 'all Health Connect import tests passed' AS result;

ROLLBACK;
