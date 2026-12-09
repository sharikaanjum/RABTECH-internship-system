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

----------------------------------------------------------------------------------------------------------------------------

CREATE TABLE enrollment (
    enrollment_id  integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id     integer NOT NULL
                   REFERENCES student (student_id) ON DELETE RESTRICT,
    internship_id  integer NOT NULL
                   REFERENCES internship (internship_id) ON DELETE RESTRICT,
    status         text NOT NULL DEFAULT 'applied',
    CONSTRAINT chk_enrollment_status
        CHECK (status IN ('applied', 'active', 'completed', 'withdrawn')),
    CONSTRAINT uq_one_enrollment_per_student UNIQUE (student_id, internship_id),
    CONSTRAINT uq_enrollment_id_internship UNIQUE (enrollment_id, internship_id),
    CONSTRAINT uq_enrollment_id_status UNIQUE (enrollment_id, status)
);

---------------------------------------------------------------------------------------------------------------------------

CREATE TABLE submission (
    submission_id  integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id  integer NOT NULL,
    task_id        integer NOT NULL,
    internship_id  integer NOT NULL,
    status         text NOT NULL DEFAULT 'submitted',
    CONSTRAINT chk_submission_status
        CHECK (status IN ('submitted', 'accepted', 'rejected')),
    CONSTRAINT fk_submission_enrollment
        FOREIGN KEY (enrollment_id, internship_id)
        REFERENCES enrollment (enrollment_id, internship_id) ON DELETE RESTRICT,
    CONSTRAINT fk_submission_task
        FOREIGN KEY (task_id, internship_id)
        REFERENCES task (task_id, internship_id) ON DELETE RESTRICT
);

----------------------------------------------------------------------------------------------------------------------------

CREATE TABLE certificate (
    certificate_id     integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id      integer NOT NULL,
    enrollment_status  text NOT NULL DEFAULT 'completed',
    credential_id      text NOT NULL UNIQUE,
    status             text NOT NULL DEFAULT 'issued',
    issued_at          timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT chk_certificate_enrollment_completed
        CHECK (enrollment_status = 'completed'),
    CONSTRAINT chk_certificate_status
        CHECK (status IN ('issued', 'revoked')),
    CONSTRAINT uq_one_certificate_per_enrollment UNIQUE (enrollment_id),
    CONSTRAINT fk_certificate_completed_enrollment
        FOREIGN KEY (enrollment_id, enrollment_status)
        REFERENCES enrollment (enrollment_id, status) ON DELETE RESTRICT
);

