-- Local/development UI fixtures only. Run against your development database:
-- psql -d <development_database> -f sql/system-activity-test-data.sql
-- Rerunning replaces only these fixture sessions and refreshes their timestamps.
-- With the default 15-minute idle threshold, these add 8 online sessions:
-- 5 active, 3 idle; 4 transcribers (50%), 2 admins (25%), 2 other (25%).
-- The longest session belongs to system-activity-ui-longest@example.test.
-- Existing sessions contribute to the dashboard totals as well.
-- Open event-source requests remain zero: those are held in application memory.
-- The activity cleanup job will eventually purge these sessions (normally after 1 hour).
-- To remove the fixtures:
-- DELETE FROM user_activity WHERE user_id LIKE 'system-activity-ui-%@example.test';

BEGIN;

DELETE FROM user_activity WHERE user_id LIKE 'system-activity-ui-%@example.test';

INSERT INTO user_activity (id, version, user_id, ip, last_request, time_first_activity, time_last_activity)
SELECT nextval('hibernate_sequence'), 0, fixture.user_id, fixture.ip, fixture.last_request,
       localtimestamp - fixture.started_ago, localtimestamp - fixture.last_active_ago
FROM (VALUES
    ('system-activity-ui-active-1@example.test', '192.0.2.10', '/transcribe/task/1001', INTERVAL '30 minutes', INTERVAL '10 seconds'),
    ('system-activity-ui-active-2@example.test', '192.0.2.11', '/transcribe/task/1002', INTERVAL '45 minutes', INTERVAL '2 minutes'),
    ('system-activity-ui-active-admin@example.test', '198.51.100.10', '/admin/systemActivity', INTERVAL '20 minutes', INTERVAL '30 seconds'),
    ('system-activity-ui-active-other@example.test', '203.0.113.10', '/project/index', INTERVAL '12 minutes', INTERVAL '4 minutes'),
    ('system-activity-ui-longest@example.test', '2001:db8::10', '/transcribe/task/1003', INTERVAL '4 hours', INTERVAL '8 minutes'),
    ('system-activity-ui-idle-transcriber@example.test', '192.0.2.12', '/transcribe/task/1004', INTERVAL '90 minutes', INTERVAL '20 minutes'),
    ('system-activity-ui-idle-admin@example.test', '198.51.100.11', '/admin/currentUsers', INTERVAL '2 hours', INTERVAL '35 minutes'),
    ('system-activity-ui-idle-other@example.test', NULL, '/project/index?search=natural+history', INTERVAL '60 minutes', INTERVAL '50 minutes')
) AS fixture(user_id, ip, last_request, started_ago, last_active_ago);

COMMIT;
