# Architecture overview

OncoVault is the UMCCR **pipeline result data warehouse** build: a dbt project that loads
pipeline result sources from the data lake into Iceberg tables on Amazon Athena, and models them
into a Data Vault and per-tool marts. The first source is
[TidyWigits](https://github.com/umccr/tidywigits) (tidied WiGiTS tool results); more will follow.

Project docs: https://github.com/umccr/orcahouse-doc
Issues: https://github.com/umccr/orcahouse-project/issues

## Scope

- OncoVault owns the modelling of pipeline result data, from the source tables (e.g.
  `tidywigits`) to the marts. It does not produce the parquet files; that is upstream.
- The vault keeps history. Correctness and auditability (load date, last seen, hash diffs)
  come before convenience.
- Marts are what consumers query, so mart columns are a contract.

## Upstream and downstream

- Upstream (currently): [umccr/tidywigits](https://github.com/umccr/tidywigits) tidies WiGiTS outputs to
  parquet; [umccr/oncoglue](https://github.com/umccr/oncoglue) is the frontline ETL that lands
  them in the data lake (`tidywigits` Glue schema) and holds the schema translator that
  generates our raw vault `_schema.yml` ([schema-sync.md](../dev/schema-sync.md)).
- Downstream: consumers of the `mart` schema. _TBC: list consumers and the infra repo._

## Platform

- A dbt project with the `dbt-athena` adapter. Development is remote: dbt runs locally and
  builds in the dev Athena workgroup against the AWS Glue Data Catalog (`awsdatacatalog`).
  There is no local database.
- Tables are Iceberg, stored as zstd-compressed parquet on S3.
- Connection settings come from `.env`, written by `make env` from SSM. See
  [dev/README.md](../dev/README.md).

## Layers

Each folder under `models/` builds into its own schema (`dbt_project.yml`), prefixed with the
target schema (`oncovault_dev`, e.g. `oncovault_dev_dcl`).

| Folder                  | Contents                                                          |
|-------------------------|-------------------------------------------------------------------|
| `tidywigits/`           | Source declarations (`sources.yml`) for the `tidywigits` schema   |
| `dcl/raw_vault/`        | `hub_library`, `hub_workflow_run`, `link_library_workflow_run`, and `sat_<tool>_*` per WiGiTS tool sub-folder |
| `dcl/business_vault/`   | Derived satellites (e.g. `sat_tidywigits_metadata`)               |
| `mart/`                 | Consumer marts, one sub-folder per tool (`amber/`, `linx/`, ...)  |

Raw vault models are incremental (`merge`), partitioned by `load_date`, and read source files
by `batch_date` from the `initial_batch_date` var onwards.
