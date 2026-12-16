-- 5. Configure role-based permissions

BEGIN;

-- Remove default public access

REVOKE CREATE ON SCHEMA public FROM PUBLIC;

REVOKE ALL PRIVILEGES
ON ALL TABLES IN SCHEMA public
FROM PUBLIC;

REVOKE ALL PRIVILEGES
ON ALL SEQUENCES IN SCHEMA public
FROM PUBLIC;

REVOKE EXECUTE
ON ALL ROUTINES IN SCHEMA public
FROM PUBLIC;


-- 6. W&R Inspector permissions

GRANT SELECT ON
    shipments,
    shipment_items,
    freight_classes,
    terminals,
    employees,
    inspections,
    shipment_linear_measurements
TO wr_inspector;

GRANT INSERT ON
    inspections,
    shipment_linear_measurements
TO wr_inspector;

GRANT USAGE ON SEQUENCE
    inspections_inspection_id_seq,
    shipment_linear_measurements_measurement_id_seq
TO wr_inspector;


-- 7. Billing Analyst permissions

GRANT SELECT ON
    shipments,
    shipment_items,
    inspections,
    shipment_linear_measurements,
    freight_classes,
    freight_rates,
    accessorial_rates,
    revenue_adjustments,
    employees
TO billing_analyst;


-- 8. Operations Manager permissions

GRANT SELECT ON
    shipments,
    shipment_items,
    inspections,
    shipment_linear_measurements,
    revenue_adjustments,
    terminals,
    employees,
    audit_logs
TO operations_manager;


-- 9. Reporting view permissions

GRANT SELECT ON
    vw_shipment_overview,
    vw_inspection_discrepancies,
    vw_linear_footage_analysis,
    vw_revenue_adjustment_details,
    vw_terminal_revenue_performance,
    vw_executive_revenue_summary
TO billing_analyst,
   operations_manager,
   reporting_analyst;


-- 10. Protect audit logging

ALTER FUNCTION public.fn_audit_changes()
SECURITY DEFINER;

ALTER FUNCTION public.fn_audit_changes()
SET search_path = pg_catalog, public, pg_temp;

REVOKE ALL ON FUNCTION public.fn_audit_changes()
FROM PUBLIC,
     wr_inspector,
     billing_analyst,
     operations_manager,
     reporting_analyst;

REVOKE INSERT, UPDATE, DELETE, TRUNCATE
ON audit_logs
FROM wr_inspector,
     billing_analyst,
     operations_manager,
     reporting_analyst;

COMMIT;


-- 11. Verify assigned permissions

SELECT
    grantee AS role_name,
    privilege_type,
    COUNT(*) AS object_count
FROM information_schema.role_table_grants
WHERE grantee IN (
    'wr_inspector',
    'billing_analyst',
    'operations_manager',
    'reporting_analyst'
)
AND table_schema = 'public'
GROUP BY grantee, privilege_type
ORDER BY grantee, privilege_type;

-- 12. Secure billing stored procedures

BEGIN;

ALTER PROCEDURE public.sp_review_adjustment(
    INTEGER, INTEGER, VARCHAR
)
SECURITY DEFINER;

ALTER PROCEDURE public.sp_apply_adjustment(
    INTEGER
)
SECURITY DEFINER;


-- Configure secure search paths

ALTER PROCEDURE public.sp_review_adjustment(
    INTEGER, INTEGER, VARCHAR
)
SET search_path = pg_catalog, public, pg_temp;

ALTER PROCEDURE public.sp_apply_adjustment(
    INTEGER
)
SET search_path = pg_catalog, public, pg_temp;


-- Remove unauthorized execution permissions

REVOKE ALL ON PROCEDURE
    public.sp_review_adjustment(
        INTEGER, INTEGER, VARCHAR
    ),
    public.sp_apply_adjustment(INTEGER)
FROM PUBLIC,
     wr_inspector,
     operations_manager,
     reporting_analyst;


-- Allow billing analysts to execute procedures

GRANT EXECUTE ON PROCEDURE
    public.sp_review_adjustment(
        INTEGER, INTEGER, VARCHAR
    ),
    public.sp_apply_adjustment(INTEGER)
TO billing_analyst;

COMMIT;


-- 13. Verify effective role permissions

SELECT
    rolname AS role_name,

    has_table_privilege(
        rolname,
        'public.revenue_adjustments',
        'UPDATE'
    ) AS direct_billing_update,

    has_function_privilege(
        rolname,
        'public.sp_review_adjustment(integer,integer,varchar)',
        'EXECUTE'
    ) AS review_adjustments,

    has_function_privilege(
        rolname,
        'public.sp_apply_adjustment(integer)',
        'EXECUTE'
    ) AS apply_adjustments,

    has_table_privilege(
        rolname,
        'public.audit_logs',
        'SELECT'
    ) AS read_audit_logs,

    has_table_privilege(
        rolname,
        'public.audit_logs',
        'INSERT, UPDATE, DELETE, TRUNCATE'
    ) AS modify_audit_logs

FROM pg_roles
WHERE rolname IN (
    'wr_inspector',
    'billing_analyst',
    'operations_manager',
    'reporting_analyst'
)
ORDER BY rolname;
