# Design

## Context

This is a baseline. It records behaviour that is already in `main`; see proposal.md under Why.
The layers are described in [docs/architecture/README.md](../../../../docs/architecture/README.md),
and the modelling rationale is in decision record
[0003](../../../../docs/decisions/0003-raw-vault-hubs-link-and-satellites.md).

Where the behaviour lives:

- `models/dcl/business_vault/sat_tidywigits_metadata.sql`: derives from
  `sat_tidywigits_metadata_detail` (raw vault, specified in `raw-vault-loading`) and hangs off
  `link_library_workflow_run`.
- `models/mart/tidywigits_metadata.sql`: joins `hub_workflow_run`, the link and the business
  satellite, and pivots the package versions.
- Tests: `models/dcl/business_vault/sat_schema.yml`. The mart has no tests.

## Goals / Non-Goals

**Goals:**

- Capture the current behaviour of the business satellite and the metadata mart as testable
  requirements.
- Give later changes to either model a spec to modify.

**Non-Goals:**

- Changing any behaviour, config or test.
- The raw vault detail satellite (in `raw-vault-loading`) and the per-tool result marts.

## Decisions

- **One capability for the satellite and its mart.** The mart reads only this satellite and
  the hubs and link, so the two change together.
- **The mart is specified as it is today.** Its `_schema.yml` is commented out and the mart
  design is not final (PRs #27 and #29). The spec still records its current columns, so a
  later redesign is written as a change against them.

Layers covered: `dcl/business_vault/` and `mart/`. Downstream (`+` selector) of
`sat_tidywigits_metadata` is only the `tidywigits_metadata` mart, and nothing changes. No
full refresh is needed, and load history is kept. Mart columns do not change.

## Risks / Trade-offs

- [Interim mart] The mart design is not final, so this part of the spec may be replaced soon →
  that is the point of the baseline: the redesign modifies these requirements rather than
  starting from nothing.
- [Written from code] The mart has no tests and the satellite has schema tests only, so the
  requirements come from reading the SQL → the maintainer review checks them.
