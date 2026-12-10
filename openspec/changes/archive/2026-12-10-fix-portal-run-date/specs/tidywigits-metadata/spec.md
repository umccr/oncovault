# Spec Delta

## MODIFIED Requirements

### Requirement: Mart run date and storage
`portal_run_date` SHALL be the calendar date given by the first eight characters of
`portal_run_id`, read as year, month and day (`yyyyMMdd`). The mart SHALL be rebuilt in
full on each run, as an Iceberg table stored as zstd-compressed parquet and partitioned by
`portal_run_date`.

#### Scenario: Run date from the run ID
- **WHEN** `portal_run_id` is `20260102abcd1234`
- **THEN** `portal_run_date` is 2026-01-02

#### Scenario: Run date outside January
- **WHEN** `portal_run_id` is `20260315abcd1234`
- **THEN** `portal_run_date` is 2026-03-15
- **AND** the row is stored in the `portal_run_date` partition for 2026-03-15
