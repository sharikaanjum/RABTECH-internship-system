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
