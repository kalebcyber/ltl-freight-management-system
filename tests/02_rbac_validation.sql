-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- Purpose: Validate role-based access control
-- ==================================================

BEGIN;

-- Test 1: Reporting Analyst

SET LOCAL ROLE reporting_analyst;

DO $$
BEGIN
    PERFORM * FROM public.vw_executive_revenue_summary;

    RAISE NOTICE 'PASS: Reporting view access';

    BEGIN
        PERFORM * FROM public.audit_logs;

        RAISE EXCEPTION 'FAIL: Unauthorized audit access';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Audit access denied';
    END;
END;
$$;

RESET ROLE;


-- Test 2: W&R Inspector

SET LOCAL ROLE wr_inspector;

DO $$
BEGIN
    PERFORM * FROM public.shipments LIMIT 1;

    RAISE NOTICE 'PASS: Shipment access';

    BEGIN
        UPDATE public.revenue_adjustments
        SET adjustment_status = 'Applied'
        WHERE FALSE;

        RAISE EXCEPTION 'FAIL: Unauthorized billing update';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Billing update denied';
    END;
END;
$$;

RESET ROLE;


-- Test 3: Operations Manager

SET LOCAL ROLE operations_manager;

DO $$
BEGIN
    PERFORM * FROM public.audit_logs;

    RAISE NOTICE 'PASS: Manager audit access';

    BEGIN
        DELETE FROM public.audit_logs
        WHERE FALSE;

        RAISE EXCEPTION 'FAIL: Unauthorized audit deletion';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Audit deletion denied';
    END;
END;
$$;

RESET ROLE;


-- Test 4: Billing Analyst

SET LOCAL ROLE billing_analyst;

DO $$
BEGIN
    PERFORM * FROM public.revenue_adjustments LIMIT 1;

    RAISE NOTICE 'PASS: Billing record access';

    BEGIN
        UPDATE public.revenue_adjustments
        SET adjustment_status = 'Applied'
        WHERE FALSE;

        RAISE EXCEPTION 'FAIL: Direct billing update allowed';

    EXCEPTION
        WHEN insufficient_privilege THEN
            RAISE NOTICE 'PASS: Direct billing update denied';
    END;
END;
$$;

RESET ROLE;

ROLLBACK;

BEGIN;

SET LOCAL ROLE billing_analyst;

DO $$
DECLARE
    v_adjustment_id INTEGER;
    v_reviewer_id INTEGER;
BEGIN
    SELECT adjustment_id
    INTO STRICT v_adjustment_id
    FROM public.revenue_adjustments
    WHERE adjustment_status = 'Pending'
    ORDER BY adjustment_id
    LIMIT 1;

    SELECT employee_id
    INTO STRICT v_reviewer_id
    FROM public.employees
    WHERE is_active = TRUE
      AND job_title = 'Billing Analyst'
    ORDER BY employee_id
    LIMIT 1;

    CALL public.sp_review_adjustment(
        v_adjustment_id,
        v_reviewer_id,
        'Approved'
    );

    CALL public.sp_apply_adjustment(
        v_adjustment_id
    );

    IF NOT EXISTS (
        SELECT 1
        FROM public.revenue_adjustments
        WHERE adjustment_id = v_adjustment_id
          AND adjustment_status = 'Applied'
    ) THEN
        RAISE EXCEPTION 'FAIL: Billing workflow';
    END IF;

    RAISE NOTICE 'PASS: Authorized billing workflow';
END;
$$;

RESET ROLE;

ROLLBACK;