# Design

## Context

This is a baseline. It records behaviour that is already in `main`; see proposal.md under Why.
The layers are described in [docs/architecture/README.md](../../../../docs/architecture/README.md)
and the modelling rationale is in decision record
[0003](../../../../docs/decisions/0003-raw-vault-hubs-link-and-satellites.md). This file does not
repeat them.

Where the behaviour lives:

- `models/dcl/raw_vault/hub_library.sql`, `hub_workflow_run.sql`,
  `link_library_workflow_run.sql`: hubs and link, all read from `tidywigits.metadata`.
- `models/dcl/raw_vault/sat_tidywigits_metadata_detail.sql`: the metadata payload, on
  `hub_workflow_run`.
- `models/dcl/raw_vault/<tool>/sat_<tool>_<table>.sql`: 75 tool satellites over 18 tools, on
  the link. All share the same config, key columns and read window.
- `macros/generate_hash_diff.sql`: the satellite `hash_diff`.
- Tests: `hub_schema.yml`, `link_schema.yml`, `sat_schema.yml` and the generated
  `<tool>/_schema.yml` files ([schema-sync.md](../../../../docs/dev/schema-sync.md)).

## Goals / Non-Goals

**Goals:**

- Capture the current raw vault loading behaviour as testable requirements.
- Give later changes (new tools, schema updates, loading changes) a spec to modify.

**Non-Goals:**

- Changing any behaviour, config or test.
- Per-tool payload columns. They are generated from upstream and owned by the `_schema.yml`
  files, not by this spec.
- The business vault (`sat_tidywigits_metadata`) and the marts.

## Decisions

These are summaries. Decision record 0003 has the reasoning.

- **One spec for all raw vault models, not one per tool.** Every tool satellite follows the
  same pattern, so per-tool specs would repeat each other. A tool gets its own requirement only
  if its loading behaviour starts to differ.
- **`sat_tidywigits_metadata_detail` is in this capability.** It is a raw vault satellite
  loaded the same way as the others; only its parent (the workflow run hub) differs. The
  business vault satellite derived from it is left for a `tidywigits-metadata` baseline.
- **Spec what the tables do, not how.** Requirements state keys, columns, row outcomes and
  read windows. Jinja and macro details stay in the code.

Layers affected: none changed. Covered: `dcl/raw_vault/`. Downstream (`+` selector) is the
business vault and every mart, but nothing downstream changes. No full refresh is needed, and
load history is kept. Mart columns do not change.

## Risks / Trade-offs

- [Spec drift] A new tool or a change in one satellite could depart from the shared pattern
  without anyone updating the spec → changes to `models/dcl/raw_vault/` go through OpenSpec and
  modify this spec.
- [Written from code] There are no unit tests for the loading behaviour, only schema tests, so
  the requirements come from reading the SQL → the maintainer review of the draft PR checks them.
