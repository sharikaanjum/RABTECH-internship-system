# Business Rules to Executable Relational Model

RabTech Academy SQL internship, Task 2. An internship-management database in PostgreSQL where the database itself enforces five business rules.

## The five business rules

| # | Rule | Enforced by |
|---|---|---|
| R1 | A student joins a given internship only once | UNIQUE (student_id, internship_id) |
| R2 | Duration is 7, 15 or 30 days, and the end date is after the start date | CHECK constraints |
| R3 | A submission's task must belong to the same internship as its enrollment | Composite foreign keys |
| R4 | A certificate exists only for a completed enrollment, one per enrollment | Foreign key on (enrollment_id, status), UNIQUE key, transaction |
| R5 | No orphan records and no lost history | Foreign keys with ON DELETE RESTRICT, soft delete on students |

## Repository structure

| Folder | Contents |
|---|---|
| `docs/er-diagram.md` | ER diagram (Mermaid) |
| `docs/rule-matrix.md` | Rule-to-constraint matrix and the transaction boundary |
| `migrations/V000__reset.sql` | Optional reset: drops all tables |
| `migrations/V001__create_tables.sql` | Creates all seven tables and their constraints |
| `fixtures/seed.sql` | Repeatable sample data (it clears the tables first) |
| `tests/negative_tests.sql` | 13 negative tests that must be rejected by the database |

## How to run

Create an empty PostgreSQL database, open a query tool on it (pgAdmin Query Tool or `psql`), and run the files in this order:

1. `migrations/V000__reset.sql` (optional, for a clean start)
2. `migrations/V001__create_tables.sql`
3. `fixtures/seed.sql`
4. `tests/negative_tests.sql`

With `psql`:

```bash
psql -d internship_db -f migrations/V000__reset.sql
psql -d internship_db -f migrations/V001__create_tables.sql
psql -d internship_db -f fixtures/seed.sql
psql -d internship_db -f tests/negative_tests.sql
```

## Expected result

The last step prints 13 lines starting with `PASS:`. Each one shows that an invalid state or an orphan record was rejected by the database. If a rule is missing or broken, the script stops with `FAIL:`.

## Tables

`domain`, `student`, `internship`, `task`, `enrollment`, `submission`, `certificate`
