-- Reset: remove all rows and restart the ID counters
TRUNCATE certificate, submission, enrollment, task, internship, student, domain
    RESTART IDENTITY CASCADE;

-- Domains
INSERT INTO domain (name) VALUES ('SQL'), ('Python'), ('Data Science');

-- Internships
INSERT INTO internship (domain_id, title, duration_days, start_date, end_date)
SELECT d.domain_id, v.title, v.days, v.s::date, v.e::date
FROM (VALUES
    ('SQL',          'SQL Internship',          15, '2026-12-07', '2026-12-22'),
    ('Python',       'Python Internship',        7, '2026-12-07', '2026-12-14'),
    ('Data Science', 'Data Science Internship', 30, '2026-12-07', '2027-01-06')
) AS v(domain_name, title, days, s, e)
JOIN domain d ON d.name = v.domain_name;

-- Tasks
INSERT INTO task (internship_id, task_no, title)
SELECT i.internship_id, v.task_no, v.title
FROM (VALUES
    ('SQL Internship',    1, 'Business Rules to Relational Model'),
    ('SQL Internship',    2, 'Query Design'),
    ('Python Internship', 1, 'Python Basics Task')
) AS v(internship_title, task_no, title)
JOIN internship i ON i.title = v.internship_title;

-- Students
INSERT INTO student (full_name, email) VALUES
    ('Asha Kumar',  'asha@example.com'),
    ('Ravi Menon',  'ravi@example.com'),
    ('Meena Iyer',  'meena@example.com');

-- Enrollments
INSERT INTO enrollment (student_id, internship_id, status)
SELECT s.student_id, i.internship_id, v.status
FROM (VALUES
    ('asha@example.com',  'SQL Internship',    'completed'),
    ('ravi@example.com',  'SQL Internship',    'active'),
    ('meena@example.com', 'Python Internship', 'active'),
    ('asha@example.com',  'Python Internship', 'applied')
) AS v(email, internship_title, status)
JOIN student s ON s.email = v.email
JOIN internship i ON i.title = v.internship_title;

-- Submissions
INSERT INTO submission (enrollment_id, task_id, internship_id, status)
SELECT e.enrollment_id, t.task_id, e.internship_id, v.status
FROM (VALUES
    ('asha@example.com', 'SQL Internship', 1, 'accepted'),
    ('ravi@example.com', 'SQL Internship', 1, 'submitted')
) AS v(email, internship_title, task_no, status)
JOIN student s ON s.email = v.email
JOIN internship i ON i.title = v.internship_title
JOIN enrollment e ON e.student_id = s.student_id AND e.internship_id = i.internship_id
JOIN task t ON t.internship_id = i.internship_id AND t.task_no = v.task_no;

-- Certificate (only Asha's SQL enrollment is completed)
INSERT INTO certificate (enrollment_id, credential_id)
SELECT e.enrollment_id, 'CERT-0001'
FROM enrollment e
JOIN student s ON s.student_id = e.student_id
JOIN internship i ON i.internship_id = e.internship_id
WHERE s.email = 'asha@example.com' AND i.title = 'SQL Internship';
