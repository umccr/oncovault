# 3. Raw vault: library and workflow run hubs, results as link satellites

- Status: Accepted
- Date: 2026-06-01 (recorded 2026-12-09, after the fact, from the commit messages of PRs #3,
  #25 and #26)

## Context

TidyWigits tidies each WiGiTS tool's outputs into one source table per output, with one
`metadata` table per batch that lists the workflow run, the libraries (file prefixes) and the
package versions. Results only make sense per library within a workflow run. Loads must keep
history and say what was loaded, when, and from which batch.

This record is reconstructed from the commit messages. They give the shape of the model and
the role of the metadata feed. They do not record the alternatives considered, or the reasons
for the hashing and history details below.

## Decision

- **Two hubs, one link.** The baseline business keys are the library (`hub_library`) and the
  workflow run (`hub_workflow_run`). A result exists when the two form a link
  (`link_library_workflow_run`) (PR #3).
- **Hubs and link come from the metadata feed only.** The TidyWigits `metadata` table is the
  source for both hubs and the link, and records which version was loaded when (PR #3).
- **Tool results are satellites on the link**, one per TidyWigits source table, at the grain
  of the tool's table (PR #3).
- **Metadata is kept as-is in the raw vault.** `sat_tidywigits_metadata_detail` stores the
  nested payload with warehouse labels only (PR #25). Unnesting and counts belong in the
  business vault (`sat_tidywigits_metadata`, PR #26).
- **Insert-on-change history.** Keys are SHA-256 hashes of the cleaned business keys.
  Satellites add a row when their `hash_diff` changes, and every table tracks
  `last_seen_datetime`. This matches the code; the reasoning was not recorded.

The resulting behaviour is specified in `openspec/specs/raw-vault-loading/`.

## Consequences

- Adding a tool means adding satellites on the existing link; no new hub or link is needed
  while results stay at library and workflow run grain.
- A tool satellite row joins to the hubs only if `metadata` also produced the link row. The relationships tests check this.
- A result at another grain (e.g. per subject or per sample pair) would need a new hub or
  link, and a new decision.
