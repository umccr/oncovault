# Design

## Context

See proposal.md (Why) for the bug. Today all 76 marts contain this exact line:

```sql
cast(parse_datetime(substr(portal_run_id, 1, 8), 'yyyymmdd') as date) as portal_run_date,
```

Each mart then casts the result again in its final select
(`cast(portal_run_date as date) as portal_run_date`), and is partitioned by it
(`partitioned_by=['portal_run_date']`).

- Layer: `mart` only (`models/mart/<tool>/*.sql` and `models/mart/tidywigits_metadata.sql`).
  The raw vault, business vault and existing macros don't derive this date.
- Materialisation: marts are full-rebuild Iceberg tables (`+materialized: table`), not
  incremental.
- Downstream: no dbt model refs a mart, so `dbt build -s path:models/mart` covers
  everything affected. The `+` selector adds nothing.
- `tests/` is empty, and dbt-core is 1.12.3.

## Goals / Non-Goals

**Goals:**

- Correct `portal_run_date` in every mart, from one shared definition.
- Add a regression test that would have caught the January-only behaviour.

**Non-Goals:**

- Validating `portal_run_id` format. Malformed IDs fail the cast today, and they still will.
- Changing the column name, its type (`date`), the partitioning, or other mart columns.
- Removing the redundant second `cast(... as date)` in the marts' final select. It's harmless,
  and removing it would add noise to a 76-file diff.

## Decisions

### 1. One macro, `portal_run_date(column)`

Add `macros/portal_run_date.sql`. It returns the expression without an alias, and each mart
calls `{{ portal_run_date('portal_run_id') }} as portal_run_date`.

- Why: 76 copies of the same expression are what let the bug spread. A macro gives one
  place to fix and test, the same way `generate_hash_diff` works for hash diffs.
- Alternative: fix the pattern in place in all 76 files. That's a smaller diff, but it leaves
  76 copies, and a new mart copied from an old one could bring the bug back.

### 2. `date_parse` with `'%Y%m%d'`

The macro expands to `cast(date_parse(substr(<column>, 1, 8), '%Y%m%d') as date)`.

- Why: `date_parse` uses MySQL-style specifiers, where `%m` is month and `%i` is minute. That
  avoids the Joda `mm`/`MM` confusion this bug came from. Unparseable input still raises an
  error, as it does today.
- Alternative: keep `parse_datetime` and fix the pattern to `'yyyyMMdd'`. That's correct too
  (confirmed on dev with a literal), but it keeps the format that caused this bug.
- Alternative: build an ISO string and `cast(... as date)`. It needs extra string handling
  and gains nothing.

### 3. Singular test on literals

Add `tests/assert_portal_run_date_parses_month.sql`. It applies the macro to synthetic
literal run IDs and returns any row where the result differs from the expected date. It
covers 2026-01-02, 2026-03-15 and 2026-12-31.

- Why: it tests the definition every mart uses, needs no fixtures, and reads no warehouse
  data.
- Alternative: a dbt unit test on one mart. That would need mocked inputs for the hubs, the
  link and a satellite, which is heavy for a single expression.
- Limitation: it tests the macro, not each mart's use of it. Task 2.3 covers that with a
  grep after the edit.

## Risks / Trade-offs

- [Consumers see values and partitions change] → State in the PR description that
  `portal_run_date` changes for every non-January run, and for which marts.
- [A mart is missed, or the old expression returns in a new mart] → After the edit,
  `grep -rn "parse_datetime" models` must return nothing. The macro is the documented way to
  derive the date.
- [The singular test isn't picked up by `dbt build -s path:models/mart`] → Run it explicitly
  (`dbt test -s assert_portal_run_date_parses_month`) in the validation step.

## Migration Plan

1. Merge, then run `dbt build -s path:models/mart` against the target. Each mart is rebuilt
   in full with corrected dates and partitions.
2. No raw vault refresh is needed, and load history (`load_date`, `last_seen_datetime`) is
   untouched.
3. Rollback: revert the PR and rebuild the marts. They are derived and hold no history of
   their own.
