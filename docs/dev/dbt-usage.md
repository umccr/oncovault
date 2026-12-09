# dbt usage

The project has one target, `dev`, which builds into the `oncovault_dev_*` schemas in the dev
Athena workgroup. See `dbt --help` for more.

```
dbt debug
dbt clean
dbt deps
dbt compile
dbt build
dbt seed
dbt run
dbt test
```

Run a specific model by name, or a folder:

```
dbt run -s hub_workflow_run
dbt run -s models/dcl/raw_vault/amber
dbt test -s models/dcl/raw_vault/amber
```

## Full refresh

Incremental models only add new batches on later runs. `--full-refresh` reloads a model from
`initial_batch_date` onwards, **but it loses the model's load history** (`load_date`,
`last_seen_datetime`). Do not full-refresh raw vault models in the shared dev schema without a
maintainer's agreement.

```
dbt run -s hub_workflow_run --full-refresh
dbt run -s models/dcl/raw_vault/amber --full-refresh
```
