# Tasks

Retrospective baseline: the raw vault already shipped (PRs #3 to #25), so the tasks below
cover only capturing and checking the spec.

## 1. Verify spec against code

- [x] 1.1 Check each requirement in `specs/raw-vault-loading/spec.md` against the hub, link and metadata satellite models in `models/dcl/raw_vault/`; verified by reading them on `main` at 563153c
- [x] 1.2 Check that all 75 tool satellites share the same unique key, key columns, `record_source` and `batch_id` type; verified with a grep over `models/dcl/raw_vault/*/sat_*.sql`
- [x] 1.3 Check the referential integrity requirement against `hub_schema.yml`, `link_schema.yml`, `sat_schema.yml` and the tool `_schema.yml` files; verified that all 76 satellites have the unique-combination test and all 75 tool satellites have the link relationships test

## 2. Docs and decision

- [x] 2.1 Add decision record `docs/decisions/0003-raw-vault-hubs-link-and-satellites.md` and its index row; verified by the link resolving from `docs/decisions/README.md`

## 3. Validate

- [x] 3.1 Run `openspec validate baseline-raw-vault-loading --strict` and verify it passes
- [x] 3.2 Run `make check` and verify the pre-commit hooks pass

No dev-target build is needed: no model or macro changed.

## Workflow follow-up

- Open a draft PR for maintainer review (the change touches the raw vault spec).
- Archive with `openspec archive baseline-raw-vault-loading` to create `openspec/specs/raw-vault-loading/spec.md`.
