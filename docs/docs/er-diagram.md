# ER Diagram

```mermaid
erDiagram
    DOMAIN ||--o{ INTERNSHIP : "has"
    INTERNSHIP ||--o{ TASK : "contains"
    STUDENT ||--o{ ENROLLMENT : "joins"
    INTERNSHIP ||--o{ ENROLLMENT : "receives"
    ENROLLMENT ||--o{ SUBMISSION : "makes"
    TASK ||--o{ SUBMISSION : "answered by"
    ENROLLMENT ||--o| CERTIFICATE : "earns"

    DOMAIN {
        int domain_id PK
        text name UK
    }
    STUDENT {
        int student_id PK
        text full_name
        text email UK
        timestamptz deleted_at
    }
    INTERNSHIP {
        int internship_id PK
        int domain_id FK
        text title
        int duration_days
        date start_date
        date end_date
    }
    TASK {
        int task_id PK
        int internship_id FK
        int task_no
        text title
    }
    ENROLLMENT {
        int enrollment_id PK
        int student_id FK
        int internship_id FK
        text status
    }
    SUBMISSION {
        int submission_id PK
        int enrollment_id FK
        int task_id FK
        int internship_id FK
        text status
    }
    CERTIFICATE {
        int certificate_id PK
        int enrollment_id FK
        text enrollment_status
        text credential_id UK
        text status
        timestamptz issued_at
    }
```

## Reading the diagram

- `||` means exactly one, `o{` means zero or many, and `o|` means zero or one.
- Student and Internship are many-to-many, so Enrollment sits between them.
- An enrollment has many submissions and at most one certificate.
- Student rows are soft-deleted (`deleted_at`), so certificates and submissions stay on record.
