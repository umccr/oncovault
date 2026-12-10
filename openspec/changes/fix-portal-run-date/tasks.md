# Tasks

## 1. Macro and regression test

- [x] 1.1 Add `macros/portal_run_date.sql` with `portal_run_date(column)`, which returns
  `cast(date_parse(substr(<column>, 1, 8), '%Y%m%d') as date)` with no alias. Verify that
  `dbt compile` succeeds.
- [x] 1.2 Add `tests/assert_portal_run_date_parses_month.sql`. It applies the macro to
  synthetic literals (`20260102abcd1234`, `20260315abcd1234`, `20261231abcd1234`) and returns
  any row that doesn't match 2026-01-02, 2026-03-15 and 2026-12-31. Verify that
  `dbt test -s assert_portal_run_date_parses_month` passes on dev, and that it fails if the
  macro's format is temporarily switched to `parse_datetime(..., 'yyyymmdd')`. Revert that
  probe afterwards.
- [x] 1.3 Add one line to the dbt rules in `AGENTS.md`, next to the `generate_hash_diff`
  rule: derive `portal_run_date` with `macros/portal_run_date.sql`, never inline. Verify that
  `make check` passes.

## 2. Marts

- [x] 2.1 In all 75 tool marts under `models/mart/<tool>/`, replace the inline
  `parse_datetime(... 'yyyymmdd') ...` line with
  `{{ portal_run_date('portal_run_id') }} as portal_run_date,`. Verify that
  `grep -rl "'yyyymmdd'" models/mart/*/` returns nothing.
- [x] 2.2 Make the same replacement in `models/mart/tidywigits_metadata.sql`. Verify that
  `grep -rn "'yyyymmdd'" models` returns nothing.
- [x] 2.3 Confirm that every mart calls the macro and nothing else in `models/` derives the
  date. Verify that `grep -rl "portal_run_date('portal_run_id')" models/mart | wc -l` is 76,
  and `grep -rn "parse_datetime" models` returns nothing.

## 3. Validate on dev

- [x] 3.1 Run `dbt build -s path:models/mart` against the dev target. Verify that all 76
  marts build without errors.
- [x] 3.2 Run a read-only spot check on one mart, e.g. `select portal_run_id, portal_run_date
  from <mart> limit 5`. Verify that each date matches the first eight characters of its run
  ID, and that at least one row is outside January if the data has one. Don't copy the
  results anywhere.
- [x] 3.3 Run `make check` and review `git diff --stat`. Verify that only the macro, the
  test, `AGENTS.md`, the 76 marts and this change's files changed.

## Workflow follow-up

- Open the PR as a draft for maintainer review. The description should say that
  `portal_run_date` values and partitions change for every non-January run, while column
  names and types stay the same.
- After merge, archive the change. That promotes the two MODIFIED requirements into
  `openspec/specs/`.
