# Proposal

## Why

The per-tool result marts under `models/mart/<tool>/` are already built, but their behaviour
has no spec. A first set shipped in PR [#27](https://github.com/umccr/oncovault/pull/27)
(2026-06-18), and PR [#29](https://github.com/umccr/oncovault/pull/29) (2026-09-03) exposed
every tool satellite as a mart, following the warehouse meeting of 2026-08-26. This baseline
records the current behaviour as the `result-marts` spec, so that the mart redesign and later
changes can be written as changes against it.

This change is retrospective: **no code changes**.

## What Changes

- Adds the `result-marts` spec, describing the behaviour as it is in `main` today.
- No change to models, macros or tests.
- No new decision record. PR #29 describes the pass-through marts as an interim arrangement,
  not a settled decision.

## Capabilities

### New Capabilities

- `result-marts`: how tool results are exposed to consumers. Covers the 75 tool marts (one
  per tool satellite): naming, grain, columns, run-level version marts, the run date and
  storage.

### Modified Capabilities

None. The `tidywigits_metadata` mart stays in `tidywigits-metadata`.

## Impact

- Code: none. The behaviour lives in `models/mart/<tool>/*.sql`.
- Docs: none.
- The spec covers mart columns, which are a consumer contract, so a maintainer should review
  it as a draft PR before it is archived.
