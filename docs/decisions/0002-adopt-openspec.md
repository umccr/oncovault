# 2. Spec-driven changes with OpenSpec

- Status: Accepted
- Date: 2026-12-09

## Context

Developers use two coding agents, Kiro (`kiro-cli`) and Claude Code. We want a spec-driven
workflow in which both feel native, with specs owned by the repository rather than by one
agent. Options considered: Kiro specs, OpenSpec, GitHub Spec Kit and BMAD.

- Kiro specs are Kiro-native; Claude Code users would work inside another agent's process.
- Spec Kit is suited to greenfield work with heavier, gated phases.
- BMAD's role-based process is too heavy for per-repo work.

On 2026-11-25 the warehouse team agreed to pilot OpenSpec in the technical warehouse repos and
revisit it if it doesn't work
([orcahouse-project#96](https://github.com/umccr/orcahouse-project/issues/96)). OrcaNexus and
OrcaVault were set up first; OncoVault follows the OrcaVault layout.

## Decision

We use OpenSpec for both agents (Kiro and Claude Code).

- In-flight work lives in `openspec/changes/<name>/`; archiving merges behaviour into
  `openspec/specs/`.
- Agent rules live in `AGENTS.md`, which Kiro loads natively and `CLAUDE.md` imports.
  `.kiro/steering/` holds pointers only.
- Long-lived context stays outside OpenSpec, in team-owned `docs/`: architecture in
  `docs/architecture/`, decisions in `docs/decisions/`.
- Existing features get no baseline specs up front. A baseline change is written when someone
  first changes that feature ([spec-driven.md](../dev/spec-driven.md)).

How we work with it: [docs/dev/spec-driven.md](../dev/spec-driven.md).

## Consequences

- Both agents get the same OpenSpec skills and read the same specs.
- `openspec/specs/` starts empty, so early changes carry more context in their design.
- Specs are plain Markdown in Git, so a later move to another framework changes the workflow
  wrapper, not the content.

## References

- [Warehouse meeting 2026-11-25](https://github.com/umccr/management-knowledgebase/blob/main/PlatformServices/Meetings/Project/2026-11-25-warehouse.md)
  (knowledge base, private repository): framework comparison and the decision to pilot OpenSpec.
