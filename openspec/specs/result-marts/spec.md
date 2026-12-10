# result-marts Specification

## Purpose

Exposes each tool's results from the raw vault as a flat table that consumers can query by
workflow run and library, without joining hubs, links and satellites themselves.

## Requirements

### Requirement: One mart per tool satellite
For each tool satellite `sat_<tool>_<table>`, the mart layer SHALL build a table
`<tool>_<table>` in the mart schema. The mart SHALL read only that satellite, the link and the
hubs.

#### Scenario: Mart for a satellite
- **WHEN** the raw vault has `sat_amber_qc`
- **THEN** the mart schema has a table `amber_qc` built from it

### Requirement: Library-level mart rows
Except for the run-level version marts, a mart SHALL have one row for each satellite row
whose link key joins to the link and to both hubs. Satellite rows that do not join SHALL NOT
appear.

#### Scenario: Satellite row with its link and hubs
- **WHEN** `sat_amber_qc` has a row for (`L_A`, `run_1`) and the link and both hubs have those keys
- **THEN** `amber_qc` has a row with `portal_run_id` = `run_1` and `library_id` = `L_A` and that row's values

#### Scenario: Satellite row without a link
- **WHEN** a satellite row's link key is not in the link
- **THEN** the mart has no row for it

### Requirement: Library-level mart columns
A library-level mart SHALL have the columns `portal_run_id` (`varchar(16)`),
`portal_run_date` (`date`) and `library_id` (`varchar(64)`), followed by the satellite's
payload columns with the same names, order and types. It SHALL NOT expose the satellite's
hash keys, `load_date`, `hash_diff`, `record_source`, `last_seen_datetime`, `batch_id` or
`batch_date`.

#### Scenario: Columns of a library-level mart
- **WHEN** `sat_amber_qc` has payload columns `qc_status`, `contamination`, `consanguinity` and `uniparental_disomy`
- **THEN** `amber_qc` has exactly `portal_run_id`, `portal_run_date`, `library_id`, `qc_status`, `contamination`, `consanguinity` and `uniparental_disomy`

### Requirement: Run-level version marts
The marts `amber_version`, `cobalt_version`, `linx_version` and `purple_version` SHALL be at
workflow run level: columns `portal_run_id`, `portal_run_date`, `version` and `date_build`, no
`library_id`, and no duplicate rows.

#### Scenario: Same version for two libraries
- **WHEN** `sat_purple_version` has the same `version` and `date_build` for (`L_A`, `run_1`) and (`L_B`, `run_1`)
- **THEN** `purple_version` has one row for `run_1`

### Requirement: Run date
Every mart SHALL carry `portal_run_date`, the calendar date given by the first eight
characters of `portal_run_id`, read as year, month and day (`yyyyMMdd`).

#### Scenario: Run date from the run ID
- **WHEN** `portal_run_id` is `20260102abcd1234`
- **THEN** `portal_run_date` is 2026-01-02

#### Scenario: Run date outside January
- **WHEN** `portal_run_id` is `20260315abcd1234`
- **THEN** `portal_run_date` is 2026-03-15

### Requirement: Mart storage
Each mart SHALL be rebuilt in full on each run, as an Iceberg table stored as zstd-compressed
parquet and partitioned by `portal_run_date`.

#### Scenario: Rebuild
- **WHEN** a dbt run builds `amber_qc`
- **THEN** the table is replaced with the current join of its satellite, the link and the hubs
