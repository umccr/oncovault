# tidywigits-metadata Specification

## Purpose

Derives per-library package versions and batch counts from the TidyWigits batch metadata, and
exposes, per workflow run and batch, which TidyWigits and nemo versions produced the results.

## Requirements

### Requirement: Business satellite grain
`sat_tidywigits_metadata` SHALL hold, for each `sat_tidywigits_metadata_detail` row, one row
per distinct file prefix (the library) and per entry of `pkg_versions` (the package). Each row
SHALL be keyed by the link key of that library and the row's workflow run. A batch with no
package entries SHALL still give one row per library, with null `pkg_name` and `pkg_version`.

#### Scenario: Two libraries, two packages
- **WHEN** a detail row for `run_1` in `batch_1` has files with prefixes `L_A` and `L_B` and packages `tidywigits` and `nemo`
- **THEN** the satellite has four rows: (`L_A`, `tidywigits`), (`L_A`, `nemo`), (`L_B`, `tidywigits`), (`L_B`, `nemo`), each under the link key of its library and `run_1`

#### Scenario: Repeated prefix
- **WHEN** the files of a detail row list prefix `L_A` three times
- **THEN** `L_A` gives one row per package, not three

#### Scenario: No package entries
- **WHEN** a detail row has an empty `pkg_versions` and files with prefix `L_A`
- **THEN** the satellite has one row for `L_A` with null `pkg_name` and `pkg_version`

### Requirement: Batch counts
Each satellite row SHALL carry `batch_file_count`, the number of entries in the batch's
`files` (0 when `files` is null), and `batch_table_count`, the number of distinct `tbl` values
in `files`. Both describe the whole batch, so every row of the batch has the same counts.

#### Scenario: Files across tables
- **WHEN** a batch lists five files whose `tbl` values are `amber_qc`, `purple_qc`, `purple_qc`, `purple_qc` and `amber_qc`
- **THEN** every row of that batch has `batch_file_count` = 5 and `batch_table_count` = 2

### Requirement: Satellite history
The satellite SHALL hold one row per link key, `load_date` and `hash_diff`. `hash_diff` covers
`batch_id`, `batch_date`, `batch_file_count`, `batch_table_count`, `pkg_name` and
`pkg_version`. A row whose key, `load_date` and `hash_diff` already exist SHALL only update
`last_seen_datetime`; any other row SHALL be added.

#### Scenario: Same content in the same run date
- **WHEN** the row for (`L_A`, `run_1`, `tidywigits`) is derived twice on the same run date with the same values
- **THEN** the satellite keeps one row and updates its `last_seen_datetime`

#### Scenario: New package version
- **WHEN** `run_1` arrives in `batch_2` with a different `tidywigits` version
- **THEN** a new row is added and the `batch_1` row is kept

### Requirement: Satellite audit columns
Each satellite row SHALL carry `load_date` (the date the dbt run started),
`last_seen_datetime` (the timestamp the dbt run started), `record_source` =
`sat_tidywigits_metadata_detail`, and the `batch_id` and `batch_date` of its detail row.

#### Scenario: Derived row
- **WHEN** a dbt run starting at 2026-01-02 03:00 derives a new row from `batch_1`
- **THEN** the row has `load_date` = 2026-01-02, `last_seen_datetime` = 2026-01-02 03:00, `record_source` = `sat_tidywigits_metadata_detail` and `batch_id` = `batch_1`

### Requirement: Satellite read window
On a first build the satellite SHALL derive from every `sat_tidywigits_metadata_detail` row. On
an incremental run it SHALL derive only from detail rows with `batch_date` on or after the
latest `load_date` in the satellite.

#### Scenario: First build
- **WHEN** the satellite is built for the first time
- **THEN** it derives rows from every detail row, whatever its `batch_date`

#### Scenario: Incremental run
- **WHEN** the latest `load_date` in the satellite is 2026-01-05
- **THEN** the run derives rows only from detail rows with `batch_date` on or after 2026-01-05

### Requirement: Satellite storage and tests
The satellite SHALL be an Iceberg table stored as zstd-compressed parquet, partitioned by
`load_date` and loaded incrementally by merge, and a run SHALL fail rather than alter the table
if its columns change. The project tests SHALL check that it is unique on link key,
`load_date` and `hash_diff`, and that every row refers to an existing link key.

#### Scenario: Row without a link
- **WHEN** the satellite has a row for (`L_C`, `run_2`) and the link has no such pair
- **THEN** `dbt test` fails the relationships test for `sat_tidywigits_metadata`

### Requirement: Mart grain and columns
The `tidywigits_metadata` mart SHALL have one row per workflow run, batch and batch counts,
with columns `portal_run_id`, `portal_run_date`, `batch_id`, `batch_date`,
`batch_file_count`, `batch_table_count`, `tidywigits_version` and `nemo_version`. Libraries
are not exposed, and packages other than `tidywigits` and `nemo` are not exposed.

#### Scenario: Versions pivoted per run and batch
- **WHEN** the satellite has rows for `L_A` and `L_B` in `run_1`, `batch_1`, with packages `tidywigits` 1.0 and `nemo` 2.0
- **THEN** the mart has one row for (`run_1`, `batch_1`) with `tidywigits_version` = 1.0 and `nemo_version` = 2.0

#### Scenario: Package missing from a batch
- **WHEN** a batch has no `nemo` package entry
- **THEN** its mart row has a null `nemo_version`

#### Scenario: Other packages
- **WHEN** a batch also lists a package `other_pkg`
- **THEN** the mart has no column for it and the row is otherwise unchanged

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
