CREATE TABLE domain (
    domain_id  integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name       text NOT NULL UNIQUE
);

----------------------------------------------------------------------------------------------------------------------------

CREATE TABLE student (
    student_id  integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   text NOT NULL,
    email       text NOT NULL UNIQUE,
    deleted_at  timestamptz
);

-----------------------------------------------------------------------------------------------------------------------------

CREATE TABLE internship (
    internship_id  integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    domain_id      integer NOT NULL
                   REFERENCES domain (domain_id) ON DELETE RESTRICT,
    title          text NOT NULL,
    duration_days  integer NOT NULL,
    start_date     date NOT NULL,
    end_date       date NOT NULL,
    CONSTRAINT chk_internship_duration
        CHECK (duration_days IN (7, 15, 30)),
    CONSTRAINT chk_internship_dates
        CHECK (end_date > start_date)
);

--------------------------------------------------------------------------------------------------------------------------

CREATE TABLE task (
    task_id        integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    internship_id  integer NOT NULL
                   REFERENCES internship (internship_id) ON DELETE RESTRICT,
    task_no        integer NOT NULL,
    title          text NOT NULL,
    CONSTRAINT chk_task_no_positive CHECK (task_no > 0),
    CONSTRAINT uq_task_per_internship UNIQUE (internship_id, task_no),
    CONSTRAINT uq_task_id_internship UNIQUE (task_id, internship_id)
);
