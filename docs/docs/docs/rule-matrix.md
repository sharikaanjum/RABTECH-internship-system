# Rule-to-Constraint Matrix

| Rule | Business meaning | Enforced by | Proof (negative test) |
|---|---|---|---|
| R1 | A student joins an internship only once | `uq_one_enrollment_per_student` UNIQUE (student_id, internship_id) | R1 duplicate enrollment rejected |
| R2 | Duration is 7, 15 or 30 days, and the end date is after the start date | `chk_internship_duration`, `chk_internship_dates` | R2 duration of 10 days rejected; R2 end date before start date rejected |
| R3 | A submission's task must belong to the same internship as its enrollment | Composite foreign keys `fk_submission_enrollment` and `fk_submission_task`, backed by `uq_enrollment_id_internship` and `uq_task_id_internship` | R3 task from another internship rejected |
| R4 | A certificate exists only for a completed enrollment, one per enrollment | `fk_certificate_completed_enrollment`, `chk_certificate_enrollment_completed`, `uq_one_certificate_per_enrollment`, backed by `uq_enrollment_id_status`, plus a transaction | R4 certificate for active enrollment rejected; R4 second certificate rejected; R4 certified enrollment cannot leave completed |
| R5 | No orphan records, and history is never lost | Every foreign key is `NOT NULL` with `ON DELETE RESTRICT`. Students use soft delete (`deleted_at`). | R5 task for missing internship rejected; R5 enrollment for missing student rejected; R5 internship with children cannot be deleted; R5 domain with internships cannot be deleted |
| Status lists | Only valid lifecycle states | `chk_enrollment_status`, `chk_submission_status`, `chk_certificate_status` | Invalid enrollment status rejected; Invalid submission status rejected |

## Transaction boundary (Rule R4)

Completing an enrollment and issuing its certificate must succeed or fail together:

```sql
BEGIN;
UPDATE enrollment SET status = 'completed' WHERE enrollment_id = :id;
INSERT INTO certificate (enrollment_id, credential_id) VALUES (:id, :credential);
COMMIT;
```

If either statement fails, `ROLLBACK` undoes both. The foreign key then guarantees that no certificate can exist for an enrollment that isn't `completed`.

## Error codes used in the tests

| Code | Meaning |
|---|---|
| 23505 | unique violation |
| 23514 | check violation |
| 23503 | foreign key violation |
| 23001 | restrict violation (delete blocked) |
