# Proposal

## Why

Every mart derives `portal_run_date` with
`parse_datetime(substr(portal_run_id, 1, 8), 'yyyymmdd')`. `parse_datetime` takes a
Joda-Time pattern, where `mm` means minute and `MM` means month. The month is never parsed,
so it defaults to January. For example, `20260315` parses as 2026-01-15 00:03. So
`portal_run_date` is wrong for every run outside January. Because the marts are partitioned
by `portal_run_date`, those rows also sit in the wrong partition.

The current specs miss this. They say only "the date derived from the first eight characters
of `portal_run_id`", and their only example is a January date, which gives the same result
under the wrong pattern and the right one.

## What Changes

- Fix the derivation of `portal_run_date` in all 76 marts: the 75 tool marts under
  `models/mart/<tool>/` and `models/mart/tidywigits_metadata.sql`.
- Move the derivation into a single macro so that all marts share one tested definition.
- Add a test that uses a non-January run ID.
- Make the two spec requirements name the `yyyyMMdd` format, and add a non-January
  scenario.
- **BREAKING (values only)**: `portal_run_date` changes for every run outside January, and
  those rows move to a different partition. The column's name and type stay the same.
  Consumers that filter on `portal_run_date` will get different results.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `result-marts`: requirement **Run date** now names the format and adds a non-January
  scenario.
- `tidywigits-metadata`: requirement **Mart run date and storage** now names the format and
  adds a non-January scenario.

## Impact

- Code: the 76 mart models, one new macro under `macros/`, and one new test.
- Data: the marts are full-rebuild tables, so the next `dbt build` rewrites them with
  correct dates and partitions. The raw vault and business vault are untouched. No
  `--full-refresh` is needed and no load history is lost.
- Consumers: anyone filtering or grouping on `portal_run_date` sees the corrected values.
  Call this out in the PR description.
- Out of scope: the satellite read window (`batch_date >= max(load_date)`), and marts not
  filtering to the latest satellite version.
- This changes the values of a mart column and two existing specs, so a maintainer should
  review it as a draft PR before apply.
