-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- Purpose: Final system integration validation
-- ==================================================

WITH validation AS (

    SELECT
        1 AS test_id,
        'Database tables' AS test_name,
        12::NUMERIC AS expected,
        COUNT(*)::NUMERIC AS actual
    FROM information_schema.tables
    WHERE table_schema = 'public'
      AND table_type = 'BASE TABLE'

    UNION ALL

    SELECT 2, 'Customers', 500, COUNT(*)
    FROM customers

    UNION ALL

    SELECT 3, 'Terminals', 25, COUNT(*)
    FROM terminals

    UNION ALL

    SELECT 4, 'Employees', 100, COUNT(*)
    FROM employees

    UNION ALL

    SELECT 5, 'Freight classes', 18, COUNT(*)
    FROM freight_classes

    UNION ALL

    SELECT 6, 'Shipments', 10000, COUNT(*)
    FROM shipments

    UNION ALL

    SELECT 7, 'Freight items', 15000, COUNT(*)
    FROM shipment_items

    UNION ALL

    SELECT 8, 'Inspections', 3000, COUNT(*)
    FROM inspections

    UNION ALL

    SELECT 9, 'Linear measurements', 12000, COUNT(*)
    FROM shipment_linear_measurements

    UNION ALL

    SELECT 10, 'Revenue adjustments', 2212, COUNT(*)
    FROM revenue_adjustments

    UNION ALL

    SELECT 11, 'Adjustment categories', 5,
        COUNT(DISTINCT adjustment_type)
    FROM revenue_adjustments

    UNION ALL

    SELECT 12, 'Net potential adjustment', 337944.30,
        SUM(adjustment_amount)
    FROM revenue_adjustments

    UNION ALL

    SELECT 13, 'Pending adjustments', 2212, COUNT(*)
    FROM revenue_adjustments
    WHERE adjustment_status = 'Pending'

    UNION ALL

    SELECT 14, 'Reporting views', 6, COUNT(*)
    FROM information_schema.views
    WHERE table_schema = 'public'
      AND table_name LIKE 'vw_%'

    UNION ALL

    SELECT 15, 'Reusable functions', 5, COUNT(*)
    FROM information_schema.routines
    WHERE routine_schema = 'public'
      AND routine_name IN (
          'fn_freight_charge',
          'fn_billable_linear_feet',
          'fn_is_extreme_length',
          'fn_linear_footage_charge',
          'fn_revenue_adjustment'
      )

    UNION ALL

    SELECT 16, 'Billing procedures', 2, COUNT(*)
    FROM information_schema.routines
    WHERE routine_schema = 'public'
      AND routine_type = 'PROCEDURE'
      AND routine_name IN (
          'sp_review_adjustment',
          'sp_apply_adjustment'
      )

    UNION ALL

    SELECT 17, 'Audit triggers', 4,
        COUNT(DISTINCT trigger_name)
    FROM information_schema.triggers
    WHERE trigger_schema = 'public'
      AND trigger_name LIKE 'trg_audit_%'

    UNION ALL

    SELECT 18, 'Database security roles', 4, COUNT(*)
    FROM pg_roles
    WHERE rolname IN (
        'wr_inspector',
        'billing_analyst',
        'operations_manager',
        'reporting_analyst'
    )

    UNION ALL

    SELECT 19, 'Performance indexes', 2, COUNT(*)
    FROM pg_indexes
    WHERE schemaname = 'public'
      AND indexname IN (
          'idx_shipments_customer_id',
          'idx_inspections_employee_id'
      )

    UNION ALL

    SELECT 20, 'Incorrect adjustment calculations', 0,
        COUNT(*)
    FROM revenue_adjustments
    WHERE adjustment_amount <>
          corrected_charge - original_charge

)

SELECT
    test_id,
    test_name,
    expected,
    actual,
    CASE
        WHEN actual = expected THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result
FROM validation
ORDER BY test_id;