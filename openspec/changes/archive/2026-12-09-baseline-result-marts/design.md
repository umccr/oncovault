# Design

## Context

This is a baseline. It records behaviour that is already in `main`; see proposal.md under Why.
The layers are described in [docs/architecture/README.md](../../../../docs/architecture/README.md).
The satellites the marts read are specified in `raw-vault-loading`.

Where the behaviour lives:

- `models/mart/<tool>/<tool>_<table>.sql`: 75 marts over 18 tools. 71 are library-level and
  share one pattern; the 4 `*_version` marts are run-level.
- `models/mart/_schema.yml`: commented out. The marts have no column declarations or tests.
- `dbt_project.yml`: the `mart` folder builds into the mart schema as tables.

## Goals / Non-Goals

**Goals:**

- Capture the current mart behaviour as testable requirements.
- Give the mart redesign a spec to modify.

**Non-Goals:**

- Changing any behaviour, config or test, or adding the missing `_schema.yml`.
- Per-tool payload columns. The spec ties them to the satellite's columns rather than listing
  them.
- The `tidywigits_metadata` mart (in `tidywigits-metadata`).

## Decisions

- **One spec for all tool marts, not one per tool.** All 71 library-level marts follow the same
  pattern, and the 4 version marts share another; checked by comparing their columns with
  each satellite's.
- **Columns specified by reference to the satellite.** Payload columns come from upstream via
  the satellite `_schema.yml`, so the spec says "same names, order and types" instead of
  repeating them.
- **The marts are specified as they are today.** The mart design is not final (PRs #27 and
  #29). The spec still records the current columns, since consumers may already query them.

Layers covered: `mart/`. Nothing is downstream of the marts in this project, and nothing
changes. No full refresh is needed. Mart columns do not change.

## Risks / Trade-offs

- [Interim marts] The redesign may replace most of this spec → it is written as a change
  against these requirements, which makes the impact on consumers visible.
- [No tests] The marts have no schema tests, so the spec comes from reading the SQL and
  comparing it with the satellites → the maintainer review checks it.
