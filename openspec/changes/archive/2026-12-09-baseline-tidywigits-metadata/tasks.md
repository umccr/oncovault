# Tasks

Retrospective baseline: the business satellite shipped in PR #26 and the mart in PR #29, so
the tasks below cover only capturing and checking the spec.

## 1. Verify spec against code

- [x] 1.1 Check the business satellite requirements against `models/dcl/business_vault/sat_tidywigits_metadata.sql` and `sat_schema.yml`; verified by reading them on `main` at 4a8e104
- [x] 1.2 Check the mart requirements against `models/mart/tidywigits_metadata.sql`; verified by reading it on `main` at 4a8e104
- [x] 1.3 Check the `portal_run_date` scenario on the dev target; verified with a literal-only `dbt show --inline` query (no warehouse data read)

## 2. Docs and decision

- [x] 2.1 Confirm no new decision record is needed; the modelling choice is in decision 0003

## 3. Validate

- [x] 3.1 Run `openspec validate baseline-tidywigits-metadata --strict` and verify it passes
- [x] 3.2 Run `make check` and verify the pre-commit hooks pass

No dev-target build is needed: no model or macro changed.

## Workflow follow-up

- Archive with `openspec archive baseline-tidywigits-metadata` to create `openspec/specs/tidywigits-metadata/spec.md`.
