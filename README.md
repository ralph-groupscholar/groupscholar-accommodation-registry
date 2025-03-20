# Group Scholar Accommodation Registry

SQL-first registry for tracking scholar accommodation requests, approvals, and follow-ups. This repository provides the schema, views, seed data, and SQL-based tests for operational reporting.

## Features
- Structured request intake table with priority, status, and decision history.
- Follow-up task tracking with overdue and SLA risk views.
- Communication log for outbound/inbound touchpoints.
- Tags for grouping requests across programs and needs.
- Decision latency, pipeline mix, and accommodation timeline views.
- Production seed data to make dashboards immediately useful.

## Tech
- SQL (PostgreSQL)
- Shell scripts for applying migrations and running tests

## Setup

1. Export the production database URL (do not commit credentials):

```bash
export GS_DB_URL="postgresql://USER:PASSWORD@HOST:PORT/DBNAME"
```

2. Apply schema, views, and seed data:

```bash
./scripts/apply_prod.sh
```

3. Run SQL tests:

```bash
./scripts/run_tests.sh
```

## Notes
- All objects live in the `gs_accommodation_registry` schema.
- Each run of the seed script uses `ON CONFLICT` to avoid duplicating tags.
