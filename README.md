# Group Scholar Office Hours Ledger

A Guile Scheme CLI to log mentor office hours slots, capture scholar bookings, and summarize attendance trends. Built for Group Scholar program operations to keep office hours organized and searchable.

## Features
- Add office hours slots with mentor, mode, capacity, and location details.
- Record scholar bookings tied to specific slots.
- Mark attendance outcomes for each booking.
- Summarize bookings and attendance by mentor across a date range.
- PostgreSQL-backed storage with seed data for quick startup.

## Tech
- Guile Scheme (CLI)
- PostgreSQL

## Setup

### 1) Environment variables
Set Postgres connection variables before running the CLI:

```
export PGHOST=...
export PGPORT=...
export PGUSER=...
export PGPASSWORD=...
export PGDATABASE=...
```

### 2) Schema and seed data
Run the schema + seed scripts once:

```
psql -X -f scripts/schema.sql
psql -X -f scripts/seed.sql
```

## Usage

```
./bin/gs-office-hours add-slot 2026-02-10 09:00 10:00 "Avery Liu" "Zoom" virtual 6
./bin/gs-office-hours list-slots 2026-02-01 2026-02-28
./bin/gs-office-hours book 1 "Marisol Rivera" marisol.rivera@example.org
./bin/gs-office-hours checkin 3 true
./bin/gs-office-hours summary 2026-02-01 2026-02-28
```

## Testing

```
guile -s tests/core-test.scm
```

## Project Files
- `gs-office-hours.scm`: CLI entrypoint.
- `lib/office-hours-core.scm`: shared helpers and query builder.
- `scripts/schema.sql`: schema definition.
- `scripts/seed.sql`: seed data.

## Notes
- This CLI shells out to `psql` for queries. Keep `psql` available in your PATH.
- Tables live under the `gs_office_hours` schema.
