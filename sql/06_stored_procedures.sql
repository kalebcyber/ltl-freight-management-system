-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- File: 06_stored_procedures.sql
-- Purpose: Revenue adjustment approval workflow
-- ==================================================


-- 1. Review a pending revenue adjustment

CREATE OR REPLACE PROCEDURE sp_review_adjustment(
    p_adjustment_id INTEGER,
    p_reviewer_id INTEGER,
    p_decision VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_decision IS NULL
        OR p_decision NOT IN ('Approved', 'Rejected')
    THEN
        RAISE EXCEPTION
            'Decision must be Approved or Rejected';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM employees
        WHERE employee_id = p_reviewer_id
            AND is_active = TRUE
            AND job_title IN (
                'Operations Supervisor',
                'Billing Analyst'
            )
    ) THEN
        RAISE EXCEPTION
            'Invalid or unauthorized reviewer';
    END IF;

    UPDATE revenue_adjustments
    SET
        adjustment_status = p_decision,
        reviewed_by = p_reviewer_id,
        reviewed_at = CURRENT_TIMESTAMP
    WHERE adjustment_id = p_adjustment_id
        AND adjustment_status = 'Pending';

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Adjustment does not exist or is not pending';
    END IF;

    RAISE NOTICE
        'Adjustment % successfully %',
        p_adjustment_id,
        p_decision;
END;
$$;


-- 2. Apply an approved revenue adjustment

CREATE OR REPLACE PROCEDURE sp_apply_adjustment(
    p_adjustment_id INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE revenue_adjustments
    SET adjustment_status = 'Applied'
    WHERE adjustment_id = p_adjustment_id
        AND adjustment_status = 'Approved';

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Adjustment must be approved before application';
    END IF;

    RAISE NOTICE
        'Adjustment % successfully applied',
        p_adjustment_id;
END;
$$;

COMMIT;
-- 3. Test approval, rejection and application
-- Roll back afterward to preserve original data.

BEGIN;

DO $$
DECLARE
    v_reviewer_id INTEGER;
    v_approved_id INTEGER;
    v_rejected_id INTEGER;
BEGIN
    SELECT employee_id
    INTO STRICT v_reviewer_id
    FROM employees
    WHERE job_title = 'Billing Analyst'
        AND is_active = TRUE
    ORDER BY employee_id
    LIMIT 1;

    SELECT adjustment_id
    INTO STRICT v_approved_id
    FROM revenue_adjustments
    WHERE adjustment_status = 'Pending'
    ORDER BY adjustment_id
    LIMIT 1;

    SELECT adjustment_id
    INTO STRICT v_rejected_id
    FROM revenue_adjustments
    WHERE adjustment_status = 'Pending'
        AND adjustment_id <> v_approved_id
    ORDER BY adjustment_id
    LIMIT 1;

    CALL sp_review_adjustment(
        v_approved_id,
        v_reviewer_id,
        'Approved'
    );

    CALL sp_review_adjustment(
        v_rejected_id,
        v_reviewer_id,
        'Rejected'
    );

    CALL sp_apply_adjustment(v_approved_id);

    IF NOT EXISTS (
        SELECT 1
        FROM revenue_adjustments
        WHERE adjustment_id = v_approved_id
            AND adjustment_status = 'Applied'
    ) THEN
        RAISE EXCEPTION 'Application test failed';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM revenue_adjustments
        WHERE adjustment_id = v_rejected_id
            AND adjustment_status = 'Rejected'
    ) THEN
        RAISE EXCEPTION 'Rejection test failed';
    END IF;

    RAISE NOTICE
        'PASS: Approval, rejection and application';
END;
$$;


-- Display workflow test results

SELECT
    adjustment_id,
    adjustment_type,
    adjustment_amount,
    adjustment_status,
    reviewed_by,
    reviewed_at
FROM revenue_adjustments
WHERE adjustment_status IN ('Applied', 'Rejected');


ROLLBACK;


-- Confirm original records remain unchanged

SELECT
    adjustment_status,
    COUNT(*) AS total_adjustments,
    SUM(adjustment_amount) AS net_adjustment
FROM revenue_adjustments
GROUP BY adjustment_status;
