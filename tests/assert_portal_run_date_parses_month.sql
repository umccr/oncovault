-- Fails if portal_run_date() does not parse the month (synthetic run IDs only).
with cases as (

    select *
    from (
        values
            ('20260102abcd1234', date '2026-01-02'),  -- pragma: allowlist secret
            ('20260315abcd1234', date '2026-03-15'),  -- pragma: allowlist secret
            ('20261231abcd1234', date '2026-12-31')   -- pragma: allowlist secret
    ) as t (portal_run_id, expected_date)

)

select
    portal_run_id,
    expected_date,
    {{ portal_run_date('portal_run_id') }} as actual_date
from cases
where {{ portal_run_date('portal_run_id') }} is distinct from expected_date
