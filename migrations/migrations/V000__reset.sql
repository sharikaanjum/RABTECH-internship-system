-- Optional: wipes the schema so V001 can be run again from a clean start.
-- Tables are dropped children-first, because a parent can't be dropped while a child points at it.
DROP TABLE IF EXISTS certificate, submission, enrollment, task, internship, student, domain CASCADE;
