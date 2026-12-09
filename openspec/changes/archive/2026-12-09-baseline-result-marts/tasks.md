# Tasks

Retrospective baseline: the marts shipped in PRs #27 and #29, so the tasks below cover only
capturing and checking the spec.

## 1. Verify spec against code

- [x] 1.1 Check that each of the 75 marts under `models/mart/<tool>/` has a matching `sat_<tool>_<table>` and references only it, the link and the hubs; verified with a script over `models/mart/` on `main` at 76aa843
- [x] 1.2 Check that the 71 library-level marts share one config and join pattern, and expose `portal_run_id`, `portal_run_date`, `library_id` and the satellite's payload columns with the same names, order and types; verified by comparing each mart's final columns with its satellite's
- [x] 1.3 Check the 4 `*_version` marts are run-level and `distinct`, without `library_id`; verified by reading them

## 2. Docs and decision

- [x] 2.1 Confirm no new decision record is needed; the pass-through marts are interim (PR #29)

## 3. Validate

- [x] 3.1 Run `openspec validate baseline-result-marts --strict` and verify it passes
- [x] 3.2 Run `make check` and verify the pre-commit hooks pass

No dev-target build is needed: no model or macro changed.

## Workflow follow-up

- Archive with `openspec archive baseline-result-marts` to create `openspec/specs/result-marts/spec.md`.
