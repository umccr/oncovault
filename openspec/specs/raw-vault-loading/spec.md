# raw-vault-loading Specification

## Purpose

The raw vault loads TidyWigits source tables into hubs, a link and satellites that keep load
history. Each table records when a key or a version of its content was first loaded and when it
was last seen, so results can be traced back to their source batch.

## Requirements

### Requirement: Raw vault tables and their sources
The raw vault SHALL build these tables from the `tidywigits` source schema:
- `hub_workflow_run`, one row per `portal_run_id` (source `metadata.input_id`).
- `hub_library`, one row per `library_id` (source `metadata.files[].prefix`).
- `link_library_workflow_run`, one row per pair of the two.
- `sat_tidywigits_metadata_detail`, the `metadata` payload per workflow run.
- `sat_<tool>_<table>`, one satellite per tool source table, on the link.

#### Scenario: Metadata feeds the hubs and the link
- **WHEN** a `metadata` row has `input_id` = `run_1` and files with prefixes `L_A` and `L_B`
- **THEN** `hub_workflow_run` has `run_1`, `hub_library` has `L_A` and `L_B`, and the link has the pairs (`L_A`, `run_1`) and (`L_B`, `run_1`)

#### Scenario: Tool satellite keys
- **WHEN** a row of source table `amber_qc` has `input_id` = `run_1`, `input_prefix` = `L_A` and `output_id` = `batch_1`
- **THEN** `sat_amber_qc` stores it under the link key of (`L_A`, `run_1`) with `batch_id` = `batch_1`

### Requirement: Business keys are cleaned
Before hashing or storing, the raw vault SHALL remove line breaks (`\n`, `\r`) from
`portal_run_id`, `library_id` and `batch_id` and trim surrounding whitespace.

#### Scenario: Key with a trailing line break
- **WHEN** a source row has `input_id` = `run_1` followed by a line break and a space
- **THEN** the key is stored and hashed as `run_1`

### Requirement: Hash keys
Hub keys SHALL be the lowercase hex SHA-256 of the cleaned business key (`workflow_run_hk`
from `portal_run_id`, `library_hk` from `library_id`). The link key `library_workflow_run_hk`
SHALL be the lowercase hex SHA-256 of `workflow_run_hk` followed by `library_hk`. All hash
keys are `varchar(64)`.

#### Scenario: Same key from different sources
- **WHEN** `run_1` appears in `metadata` and in `amber_qc`
- **THEN** both yield the same `workflow_run_hk`, so the satellite row joins to the hub row

#### Scenario: Link key order
- **WHEN** the link key for (`L_A`, `run_1`) is computed
- **THEN** it is the hash of the `run_1` hub key followed by the `L_A` hub key, not the reverse

### Requirement: Hubs and the link hold one row per key
`hub_workflow_run`, `hub_library` and `link_library_workflow_run` SHALL hold one row per hash
key. When a later run reads a key that is already present, only its `last_seen_datetime` SHALL
change; `load_date` and `record_source` keep their first-load values.

#### Scenario: Key seen again
- **WHEN** `run_1` was first loaded on day 1 and is read again on day 3
- **THEN** `hub_workflow_run` still has one `run_1` row, with `load_date` = day 1 and `last_seen_datetime` from the day 3 run

### Requirement: Satellites keep content versions
Satellites SHALL hold one row per parent key, `load_date` and `hash_diff`. `hash_diff` is a
hash of `batch_id`, `batch_date` and the satellite's payload columns, in which a null value
hashes the same as an empty string. A row whose key, `load_date` and `hash_diff` already exist
SHALL only update `last_seen_datetime`; any other row SHALL be added.

#### Scenario: Same content in the same run date
- **WHEN** a satellite row for (`L_A`, `run_1`) is read twice on the same run date with the same content
- **THEN** the satellite keeps one row and updates its `last_seen_datetime`

#### Scenario: New batch for the same run
- **WHEN** `run_1` arrives again in `batch_2` with different payload values
- **THEN** a new row is added and the `batch_1` row is kept

#### Scenario: Same content on a later run date
- **WHEN** a satellite row already loaded on day 1 is read again, unchanged, on day 2
- **THEN** a row with `load_date` = day 2 is added and the day 1 row is kept

### Requirement: Audit columns
Every raw vault table SHALL carry `load_date` (the date the dbt run started), `record_source`
and `last_seen_datetime` (the timestamp the dbt run started). `record_source` SHALL be
`tidywigits_<source table>`, e.g. `tidywigits_metadata` for the hubs and link and
`tidywigits_amber_qc` for `sat_amber_qc`. Satellites SHALL also carry `batch_id`
(`varchar(26)`) and `batch_date`.

#### Scenario: Run on a given day
- **WHEN** a dbt run starts at 2026-01-02 03:00 and loads a new hub key
- **THEN** the row has `load_date` = 2026-01-02 and `last_seen_datetime` = 2026-01-02 03:00

### Requirement: Source read window
Each model SHALL read only source files whose path ends in `<source table>.parquet`. On a first
build it SHALL read batches with `batch_date` on or after the `initial_batch_date` var. On an
incremental run it SHALL read batches with `batch_date` on or after the latest `load_date` in
the target table.

#### Scenario: First build
- **WHEN** a model is built for the first time with `initial_batch_date` = 2026-01-01
- **THEN** it reads every batch with `batch_date` on or after 2026-01-01

#### Scenario: Incremental run
- **WHEN** the latest `load_date` in the target table is 2026-01-05
- **THEN** the run reads batches with `batch_date` on or after 2026-01-05

#### Scenario: Other files in the same location
- **WHEN** the source location holds a file whose name does not end in `<source table>.parquet`
- **THEN** its rows are not read

### Requirement: Storage and schema changes
Raw vault tables SHALL be Iceberg tables stored as zstd-compressed parquet, partitioned by
`load_date`, and loaded incrementally by merge. If a model's columns no longer match the
existing table, the run SHALL fail rather than alter the table.

#### Scenario: Column added to a satellite model
- **WHEN** a satellite model gains a column and runs incrementally against the existing table
- **THEN** the model fails and the existing table is unchanged

### Requirement: Referential integrity
The project tests SHALL check that hub and link keys are unique and not null, that every link
row refers to existing `hub_workflow_run` and `hub_library` keys, that every tool satellite row
refers to an existing link key, and that every `sat_tidywigits_metadata_detail` row refers to
an existing `hub_workflow_run` key. Satellites SHALL be tested unique on key, `load_date` and
`hash_diff`.

#### Scenario: Satellite row without a link
- **WHEN** a tool satellite has a row for (`L_C`, `run_2`) and the link has no such pair
- **THEN** `dbt test` fails the relationships test for that satellite
