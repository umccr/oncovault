# Proposal

## Why

The TidyWigits metadata feature is already built, but its behaviour has no spec. The business
vault satellite `sat_tidywigits_metadata` shipped in PR
[#26](https://github.com/umccr/oncovault/pull/26) (2026-06-15), and the
`tidywigits_metadata` mart in PR [#29](https://github.com/umccr/oncovault/pull/29)
(2026-09-03). This baseline records the current behaviour as the `tidywigits-metadata` spec,
so that later changes can be written as changes against it.

This change is retrospective: **no code changes**.

## What Changes

- Adds the `tidywigits-metadata` spec, describing the behaviour as it is in `main` today.
- No change to models, macros, tests or `_schema.yml` files.
- No new decision record: the modelling choice (keep metadata as-is in the raw vault, derive
  in the business vault) is already in
  [0003](../../../../docs/decisions/0003-raw-vault-hubs-link-and-satellites.md).

## Capabilities

### New Capabilities

- `tidywigits-metadata`: how the TidyWigits batch metadata is derived and exposed. Covers the
  business vault satellite `sat_tidywigits_metadata` (per library, workflow run and package,
  with batch file and table counts) and the `tidywigits_metadata` mart (per workflow run and
  batch, with the TidyWigits and nemo versions).

### Modified Capabilities

None. The raw vault satellite `sat_tidywigits_metadata_detail` that feeds it stays in
`raw-vault-loading`.

## Impact

- Code: none. The behaviour lives in `models/dcl/business_vault/sat_tidywigits_metadata.sql`
  and `models/mart/tidywigits_metadata.sql`.
- Docs: none.
- The spec covers a mart, whose columns are a consumer contract, so a maintainer should review
  it as a draft PR before it is archived.
