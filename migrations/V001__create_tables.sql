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
