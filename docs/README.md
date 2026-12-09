# Documentation

Each fact lives in one place. Everything else links to it.

## Where things go

| Content                                  | Home                        | Rule                                                   |
|------------------------------------------|-----------------------------|--------------------------------------------------------|
| Model and column descriptions            | dbt `_schema.yml` / dbt docs | Generated. Never copied into markdown.                |
| Setup, tooling, how-to recipes, notes    | [dev/](dev/README.md)        | One topic per file. Add a line to the Index below.     |
| How the warehouse is built now           | [architecture/](architecture/README.md) | Living. Update when design changes.      |
| Why a decision was made                  | [decisions/](decisions/README.md)       | High bar, numbered, immutable. Supersede, never edit.  |
| Current behaviour (requirements)         | `openspec/specs/`           | Living. Updated only by archiving a change.            |
| In-flight change: proposal, design, tasks | `openspec/changes/<name>/` | Archived to `openspec/changes/archive/` when done.     |
| Agent rules                              | `AGENTS.md`                 | Brief. Link here instead of duplicating. `CLAUDE.md` and `.kiro/steering/` are pointers only. |
| `README.md`                              | repo root                   | About one screen: links and Quickstart. Capped at 60 lines. |

## Promotion rule

Archiving an OpenSpec change merges its behaviour deltas into `openspec/specs/`. In the same
change, also:

- Update the design docs in `docs/` if the structure changed.
- Record each real decision as an ADR in `docs/decisions/`.

The archived change folder is history and is no longer maintained.

## Index

- [architecture/README.md](architecture/README.md): overview: scope, platform, layers, upstream and downstream
- [dev/README.md](dev/README.md): setup: toolchain, AWS session, skills
- [dev/dbt-usage.md](dev/dbt-usage.md): dbt commands, selecting models, full refresh caveat
- [dev/schema-sync.md](dev/schema-sync.md): regenerating raw vault `_schema.yml` from the OncoGlue schema translator
- [dev/spec-driven.md](dev/spec-driven.md): spec-driven changes with OpenSpec, and the coding agents (Kiro, Claude Code)
- [decisions/](decisions/README.md): decision log
