# Proposal

## Why

The raw vault (hubs, link and satellites under `models/dcl/raw_vault/`) is already built, but
its loading behaviour has no spec. The hubs and link shipped in PR
[#3](https://github.com/umccr/oncovault/pull/3) (2026-06-01), the tool satellites in PRs #4 to
#20 and #24, and the TidyWigits metadata satellite in PR
[#25](https://github.com/umccr/oncovault/pull/25) (2026-06-12). This baseline records the
current behaviour as the `raw-vault-loading` spec, so that later changes (new tools, schema
updates, loading fixes) can be written as changes against it.

This change is retrospective: **no code changes**.

## What Changes

- Adds the `raw-vault-loading` spec, describing the behaviour as it is in `main` today.
- Adds decision record
  [0003](../../../../docs/decisions/0003-raw-vault-hubs-link-and-satellites.md) with the
  modelling rationale, recorded after the fact.
- No change to models, macros, tests or `_schema.yml` files.

## Capabilities

### New Capabilities

- `raw-vault-loading`: how the raw vault loads TidyWigits source tables. Covers the hubs
  (`hub_library`, `hub_workflow_run`), the link (`link_library_workflow_run`), the
  TidyWigits metadata satellite (`sat_tidywigits_metadata_detail`) and every tool satellite
  (`sat_<tool>_<table>`): business key cleaning, hash keys, history and deduplication, audit
  columns, the source read window, storage and referential integrity.

### Modified Capabilities

None.

## Impact

- Code: none. The behaviour lives in `models/dcl/raw_vault/` and
  `macros/generate_hash_diff.sql`.
- Docs: `docs/decisions/` (adds 0003 and its index row).
- Out of scope: the business vault (`sat_tidywigits_metadata`) and the marts. They get their
  own baselines when first changed.
- This touches the raw vault, so a maintainer should review it as a draft PR before it is
  archived.
