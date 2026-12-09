-- Error codes: 23505 = unique, 23514 = check, 23503 = foreign key, 23001 = restrict (delete blocked)

CREATE OR REPLACE FUNCTION expect_error(label text, stmt text, expected_state text)
RETURNS void AS $$
DECLARE
    got_state text;
BEGIN
    BEGIN
        EXECUTE stmt;
        got_state := 'NO ERROR';
    EXCEPTION WHEN OTHERS THEN
        got_state := SQLSTATE;
    END;

    IF got_state = expected_state THEN
        RAISE NOTICE 'PASS: %', label;
    ELSE
        RAISE EXCEPTION 'FAIL: % (expected %, got %)', label, expected_state, got_state;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Error codes: 23505 = unique, 23514 = check, 23503 = foreign key

-- R1: one enrollment per student per internship
SELECT expect_error('R1 duplicate enrollment rejected', $q$
    INSERT INTO enrollment (student_id, internship_id)
    VALUES (
        (SELECT student_id FROM student WHERE email = 'asha@example.com'),
        (SELECT internship_id FROM internship WHERE title = 'SQL Internship'))
$q$, '23505');

-- R2: duration and dates
SELECT expect_error('R2 duration of 10 days rejected', $q$
    INSERT INTO internship (domain_id, title, duration_days, start_date, end_date)
    VALUES ((SELECT domain_id FROM domain WHERE name = 'SQL'),
            'Bad Duration', 10, '2026-12-07', '2026-12-17')
$q$, '23514');

SELECT expect_error('R2 end date before start date rejected', $q$
    INSERT INTO internship (domain_id, title, duration_days, start_date, end_date)
    VALUES ((SELECT domain_id FROM domain WHERE name = 'SQL'),
            'Bad Dates', 15, '2026-12-22', '2026-12-07')
$q$, '23514');

-- R3: a submission's task must belong to the enrollment's internship
SELECT expect_error('R3 task from another internship rejected', $q$
    INSERT INTO submission (enrollment_id, task_id, internship_id)
    VALUES (
        (SELECT e.enrollment_id FROM enrollment e
           JOIN student s ON s.student_id = e.student_id
           JOIN internship i ON i.internship_id = e.internship_id
         WHERE s.email = 'ravi@example.com' AND i.title = 'SQL Internship'),
        (SELECT t.task_id FROM task t
           JOIN internship i ON i.internship_id = t.internship_id
         WHERE i.title = 'Python Internship' AND t.task_no = 1),
        (SELECT internship_id FROM internship WHERE title = 'SQL Internship'))
$q$, '23503');

-- R4: certificate only for a completed enrollment, only one per enrollment
SELECT expect_error('R4 certificate for active enrollment rejected', $q$
    INSERT INTO certificate (enrollment_id, credential_id)
    VALUES (
        (SELECT e.enrollment_id FROM enrollment e
           JOIN student s ON s.student_id = e.student_id
           JOIN internship i ON i.internship_id = e.internship_id
         WHERE s.email = 'ravi@example.com' AND i.title = 'SQL Internship'),
        'CERT-TEST-1')
$q$, '23503');

SELECT expect_error('R4 second certificate rejected', $q$
    INSERT INTO certificate (enrollment_id, credential_id)
    VALUES (
        (SELECT e.enrollment_id FROM enrollment e
           JOIN student s ON s.student_id = e.student_id
           JOIN internship i ON i.internship_id = e.internship_id
         WHERE s.email = 'asha@example.com' AND i.title = 'SQL Internship'),
        'CERT-TEST-2')
$q$, '23505');

SELECT expect_error('R4 certified enrollment cannot leave completed', $q$
    UPDATE enrollment SET status = 'active'
    WHERE enrollment_id = (SELECT enrollment_id FROM certificate
                           WHERE credential_id = 'CERT-0001')
$q$, '23503');

-- R5: no orphans, no deleting parents that still have children
SELECT expect_error('R5 task for missing internship rejected', $q$
    INSERT INTO task (internship_id, task_no, title) VALUES (999, 1, 'Orphan')
$q$, '23503');

SELECT expect_error('R5 enrollment for missing student rejected', $q$
    INSERT INTO enrollment (student_id, internship_id)
    VALUES (999, (SELECT internship_id FROM internship WHERE title = 'SQL Internship'))
$q$, '23503');

SELECT expect_error('R5 internship with children cannot be deleted', $q$
    DELETE FROM internship WHERE title = 'SQL Internship'
$q$, '23001');

SELECT expect_error('R5 domain with internships cannot be deleted', $q$
    DELETE FROM domain WHERE name = 'SQL'
$q$, '23001');

-- Status lists
SELECT expect_error('Invalid enrollment status rejected', $q$
    INSERT INTO enrollment (student_id, internship_id, status)
    VALUES (
        (SELECT student_id FROM student WHERE email = 'meena@example.com'),
        (SELECT internship_id FROM internship WHERE title = 'SQL Internship'),
        'banana')
$q$, '23514');

SELECT expect_error('Invalid submission status rejected', $q$
    UPDATE submission SET status = 'banana' WHERE submission_id = 1
$q$, '23514');

-- Clean up the helper
DROP FUNCTION expect_error(text, text, text);
