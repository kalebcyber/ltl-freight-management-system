-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- File: 07_audit_triggers.sql
-- Purpose: Automated database audit logging
-- ==================================================


-- 1. Create reusable audit trigger function
BEGIN;
CREATE OR REPLACE FUNCTION fn_audit_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_record_id BIGINT;
    v_old_values JSONB;
    v_new_values JSONB;
BEGIN

    IF TG_OP = 'INSERT' THEN

        v_new_values := TO_JSONB(NEW);
        v_record_id :=
            (v_new_values ->> TG_ARGV[0])::BIGINT;

    ELSIF TG_OP = 'UPDATE' THEN

        v_old_values := TO_JSONB(OLD);
        v_new_values := TO_JSONB(NEW);
        v_record_id :=
            (v_new_values ->> TG_ARGV[0])::BIGINT;

        -- Ignore updates that change nothing
        IF v_old_values = v_new_values THEN
            RETURN NEW;
        END IF;

    ELSIF TG_OP = 'DELETE' THEN

        v_old_values := TO_JSONB(OLD);
        v_record_id :=
            (v_old_values ->> TG_ARGV[0])::BIGINT;

    END IF;

    INSERT INTO public.audit_logs (
        table_name,
        record_id,
        operation_type,
        old_values,
        new_values,
        changed_by,
        changed_at
    )
    VALUES (
        TG_TABLE_NAME,
        v_record_id,
        TG_OP,
        v_old_values,
        v_new_values,
        SESSION_USER,
        CLOCK_TIMESTAMP()
    );

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;

    RETURN NEW;

END;
$$;


-- 2. Shipment audit trigger

DROP TRIGGER IF EXISTS
    trg_audit_shipments ON shipments;

CREATE TRIGGER trg_audit_shipments
AFTER INSERT OR UPDATE OR DELETE
ON shipments
FOR EACH ROW
EXECUTE FUNCTION fn_audit_changes('shipment_id');


-- 3. Inspection audit trigger

DROP TRIGGER IF EXISTS
    trg_audit_inspections ON inspections;

CREATE TRIGGER trg_audit_inspections
AFTER INSERT OR UPDATE OR DELETE
ON inspections
FOR EACH ROW
EXECUTE FUNCTION fn_audit_changes('inspection_id');


-- 4. Linear measurement audit trigger

DROP TRIGGER IF EXISTS
    trg_audit_linear_measurements
ON shipment_linear_measurements;

CREATE TRIGGER trg_audit_linear_measurements
AFTER INSERT OR UPDATE OR DELETE
ON shipment_linear_measurements
FOR EACH ROW
EXECUTE FUNCTION fn_audit_changes('measurement_id');


-- 5. Revenue adjustment audit trigger

DROP TRIGGER IF EXISTS
    trg_audit_revenue_adjustments
ON revenue_adjustments;

CREATE TRIGGER trg_audit_revenue_adjustments
AFTER INSERT OR UPDATE OR DELETE
ON revenue_adjustments
FOR EACH ROW
EXECUTE FUNCTION fn_audit_changes('adjustment_id');


-- 6. Verify installed triggers

SELECT
    event_object_table AS table_name,
    trigger_name,
    STRING_AGG(
        event_manipulation,
        ', ' ORDER BY event_manipulation
    ) AS monitored_operations,
    action_timing
FROM information_schema.triggers
WHERE trigger_schema = 'public'
    AND trigger_name LIKE 'trg_audit_%'
GROUP BY
    event_object_table,
    trigger_name,
    action_timing
ORDER BY table_name;
COMMIT;
-- 7. Test automatic billing audit logging

BEGIN;

DO $$
DECLARE
    v_adjustment_id INTEGER;
    v_reviewer_id INTEGER;
BEGIN

    SELECT adjustment_id
    INTO STRICT v_adjustment_id
    FROM revenue_adjustments
    WHERE adjustment_status = 'Pending'
    ORDER BY adjustment_id
    LIMIT 1;

    SELECT employee_id
    INTO STRICT v_reviewer_id
    FROM employees
    WHERE job_title = 'Billing Analyst'
        AND is_active = TRUE
    ORDER BY employee_id
    LIMIT 1;

    CALL sp_review_adjustment(
        v_adjustment_id,
        v_reviewer_id,
        'Approved'
    );

    CALL sp_apply_adjustment(
        v_adjustment_id
    );

    IF (
        SELECT COUNT(*)
        FROM audit_logs
        WHERE table_name = 'revenue_adjustments'
            AND record_id = v_adjustment_id
            AND operation_type = 'UPDATE'
            AND (
                (
                    old_values ->> 'adjustment_status'
                        = 'Pending'
                    AND new_values ->> 'adjustment_status'
                        = 'Approved'
                )
                OR
                (
                    old_values ->> 'adjustment_status'
                        = 'Approved'
                    AND new_values ->> 'adjustment_status'
                        = 'Applied'
                )
            )
    ) <> 2 THEN
        RAISE EXCEPTION 'Audit logging test failed';
    END IF;

    RAISE NOTICE
        'PASS: Billing workflow audit logging';

END;
$$;


-- 8. Display the automatic audit trail

SELECT
    audit_id,
    table_name,
    record_id,
    operation_type,
    old_values ->> 'adjustment_status'
        AS previous_status,
    new_values ->> 'adjustment_status'
        AS new_status,
    changed_by,
    changed_at
FROM audit_logs
ORDER BY audit_id;

ROLLBACK;

-- 9. Confirm original data remains unchanged

SELECT
    adjustment_status,
    COUNT(*) AS total_adjustments,
    SUM(adjustment_amount) AS net_adjustment
FROM revenue_adjustments
GROUP BY adjustment_status;
