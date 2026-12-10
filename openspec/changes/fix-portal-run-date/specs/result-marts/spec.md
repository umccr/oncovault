# Spec Delta

## MODIFIED Requirements

### Requirement: Run date
Every mart SHALL carry `portal_run_date`, the calendar date given by the first eight
characters of `portal_run_id`, read as year, month and day (`yyyyMMdd`).

#### Scenario: Run date from the run ID
- **WHEN** `portal_run_id` is `20260102abcd1234`
- **THEN** `portal_run_date` is 2026-01-02

#### Scenario: Run date outside January
- **WHEN** `portal_run_id` is `20260315abcd1234`
- **THEN** `portal_run_date` is 2026-03-15
