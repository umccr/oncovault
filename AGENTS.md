# Shared agent instructions

OncoVault is the UMCCR pipeline result data warehouse: a dbt project (SQL) on Amazon Athena
with Iceberg tables on S3, modelled with Data Vault 2.0 and per-tool marts over pipeline result
sources (TidyWigits first, more to come). Architecture: [docs/architecture/README.md](docs/architecture/README.md).
Docs index: [docs/README.md](docs/README.md).

This file is the single source of agent rules for all agents. Kiro loads it natively,
`CLAUDE.md` imports it, and `.kiro/steering/` holds pointers only. Use plain links here,
not `@` imports.

## Before implementation

- Read the OpenSpec change under `openspec/changes/<name>/` for the work in progress, if
  there is one, and the current behaviour in `openspec/specs/`.
- Check `docs/` for architecture and decisions (`docs/decisions/`).
- Search the repository (models, macros) before creating new models or macros.
- Inspect related tests and model `_schema.yml` before changing behaviour.

## Standards

- Respect files and directories whose names start with a dot (`.`); do not treat them as
  disposable or auto-generated unless proven so.
- Never read or echo `.env`. It holds the dev connection settings written by `make env`.
- Ignore anything under `.local/` unless the user points you to a file there; it is local
  scratch, not part of the project.
- Warehouse data is clinical genomics results. Never copy query results, identifiers
  (library, portal run, sample IDs) or other real records into code, fixtures, specs, docs,
  commit messages or PRs. Use synthetic examples.
- Do not bypass the pre-commit hooks or edit `.secrets.baseline` by hand
  (`make baseline` regenerates it).
- Work on a branch; the `no-commit-to-branch` hook blocks commits to `main`.

## dbt rules

Setup and commands: [README.md](README.md), [docs/dev/README.md](docs/dev/README.md),
[docs/dev/dbt-usage.md](docs/dev/dbt-usage.md).

- Follow the layer folders and model prefixes (`hub_`, `link_`, `sat_`), with one folder per
  WiGiTS tool under `models/dcl/raw_vault/` and `models/mart/`.
- Raw vault models are incremental Iceberg tables (`merge`, partitioned by `load_date`). Keep
  their config consistent with the neighbouring models.
- Reuse `macros/generate_hash_diff.sql` rather than re-implementing hash diffs.
- Derive `portal_run_date` with `macros/portal_run_date.sql`, never inline.
- Do not hand-edit generated `_schema.yml` files under `models/dcl/raw_vault/<tool>/`;
  regenerate them with `make up-schema-<tool>`. See [schema-sync.md](docs/dev/schema-sync.md).
- dbt is in `.venv/` (or the developer's conda env). Each shell call starts fresh, so activate
  the environment in the same command.
- Never run `--full-refresh` on raw vault models in the shared dev schema without a
  maintainer's agreement: it loses load history (`load_date`, `last_seen_datetime`).

## Docs and specs

- Do not grow `README.md`. It is the landing page (about one screen: links, Quickstart,
  Athena, Documentation), capped at 60 lines by a pre-commit hook. Put a new how-to or note
  in its own file, `docs/dev/<topic>.md`, and add one line for it to the Index in
  [docs/README.md](docs/README.md).
- Read [docs/README.md](docs/README.md) (where things go) before adding docs, and
  [docs/decisions/README.md](docs/decisions/README.md) before adding a decision record.
  Never edit an accepted decision; supersede it.
- Changes are specified with OpenSpec in `openspec/changes/<name>/`; do not hand-edit
  `openspec/specs/` outside a change.
- When archiving a change, promote structural outcomes to `docs/` and decisions to
  `docs/decisions/`.

## During implementation

- Keep changes narrowly scoped and do not change unrelated files.
- Do not weaken tests merely to make them pass.
- If a change would only work after a `--full-refresh` of the raw vault, treat that as a
  design warning, not a deployment step. Stop and consult a maintainer before going further.

## Before completion

- Validate against the dev target, for example:

  ```bash
  dbt build -s <model>+
  make check                # pre-commit hooks
  ```

- Check the final diff for accidental changes.
- Summarise assumptions, tests and known limitations.
