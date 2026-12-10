# OncoVault

<!-- Landing page only, capped at 60 lines by a pre-commit hook. Do not add content here: put a
     new how-to or note in its own docs/dev/<topic>.md and add one line to the Index in docs/README.md. -->

The pipeline result data warehouse dbt project.

For project documentation, please refer to https://github.com/umccr/orcahouse-doc

For data warehouse issue tracking, please submit an issue to https://github.com/umccr/orcahouse-project/issues

## Quickstart

Most of us develop with an agent (Claude Code or Kiro), against the remote OncoVault dev environment.

1. **Set up and connect** (you run this; it is interactive):

   ```
   python3 -m venv .venv && source .venv/bin/activate   # or conda, uv
   make install && make check

   export AWS_PROFILE=unimelb-warehouse-prod-poweruser
   aws sso login                             # any AWS login method

   make env                                  # writes .env from SSM
   dbt deps                                  # once per clone, and after dbt clean
   dbt debug                                 # expect: All checks passed!
   dbt run -s tidywigits_metadata
   ```

   Details: [docs/dev/README.md](docs/dev/README.md) and [docs/dev/dbt-usage.md](docs/dev/dbt-usage.md).

2. **Make a change** with your agent, spec first:
   [docs/dev/spec-driven.md](docs/dev/spec-driven.md).

## Athena

To query the dev warehouse in a browser:

1. Log in to the Data Warehouse AWS account console with the `AWSPowerUserAccess` role.
2. Open the Athena Query Editor.
3. Select the `Workgroup: development`.
4. Select the `Data source: AwsDataCatalog`.
5. Select the `Database: oncovault_dev_dcl`.

## Documentation

See [docs/](docs/README.md) for setup, architecture, how-to guides and decision records.
