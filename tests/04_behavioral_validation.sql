-- ==================================================
-- LTL Freight Management & Revenue Recovery System
-- Author: Kaleb Dyess
-- Purpose: Behavioral validation and billing safeguards
-- ==================================================

BEGIN;

-- TEST 1: Audit lifecycle validation

INSERT INTO shipments (
    pro_number,
    customer_id,
    origin_terminal_id,
    destination_terminal_id,
    shipment_date,
    shipment_status
)
SELECT
    'AUDITTEST01',
    (SELECT MIN(customer_id) FROM customers),
    (SELECT MIN(terminal_id) FROM terminals),
    (SELECT MAX(terminal_id) FROM terminals),
    CURRENT_DATE,
    'Pending';

UPDATE shipments
SET shipment_status = 'In Transit'
WHERE pro_number = 'AUDITTEST01';

DELETE FROM shipments
WHERE pro_number = 'AUDITTEST01';

SELECT
    audit_id,
    table_name,
    record_id,
    operation_type,
    old_values ->> 'shipment_status' AS old_status,
    new_values ->> 'shipment_status' AS new_status,
    changed_by,
    changed_at
FROM audit_logs
WHERE table_name = 'shipments'
  AND (
      old_values ->> 'pro_number' = 'AUDITTEST01'
      OR new_values ->> 'pro_number' = 'AUDITTEST01'
  )
ORDER BY audit_id;

-- TEST 2: Duplicate adjustment prevention

DO $$
DECLARE
    v_type TEXT;
    v_record revenue_adjustments%ROWTYPE;
BEGIN
    FOR v_type IN
        SELECT unnest(ARRAY[
            'Reweigh',
            'Extreme Length',
            'Linear Footage'
        ])
    LOOP
        SELECT *
        INTO v_record
        FROM revenue_adjustments
        WHERE adjustment_type = v_type
        LIMIT 1;

        IF NOT FOUND THEN
            RAISE EXCEPTION
                'No test record found for %', v_type;
        END IF;

        BEGIN
            INSERT INTO revenue_adjustments (
                inspection_id,
                measurement_id,
                original_rate_id,
                corrected_rate_id,
                accessorial_rate_id,
                adjustment_type,
                original_charge,
                corrected_charge
            )
            VALUES (
                v_record.inspection_id,
                v_record.measurement_id,
                v_record.original_rate_id,
                v_record.corrected_rate_id,
                v_record.accessorial_rate_id,
                v_record.adjustment_type,
                v_record.original_charge,
                v_record.corrected_charge
            );

            RAISE EXCEPTION
                'FAIL: Duplicate % accepted', v_type;

        EXCEPTION
            WHEN unique_violation THEN
                RAISE NOTICE
                    'PASS: Duplicate % rejected', v_type;
        END;
    END LOOP;
END $$;

-- TEST 3: Billing approval safeguard

DO $$
DECLARE
    v_adjustment_id INTEGER;
    v_rejected BOOLEAN := FALSE;
BEGIN
    SELECT adjustment_id
    INTO v_adjustment_id
    FROM revenue_adjustments
    WHERE adjustment_status = 'Pending'
    ORDER BY adjustment_id
    LIMIT 1;

    IF v_adjustment_id IS NULL THEN
        RAISE EXCEPTION 'No pending adjustment found';
    END IF;

    BEGIN
        CALL sp_apply_adjustment(v_adjustment_id);

    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM =
                'Adjustment must be approved before application'
            THEN
                v_rejected := TRUE;
                RAISE NOTICE
                    'PASS: Pending adjustment rejected';
            ELSE
                RAISE;
            END IF;
    END;

    IF NOT v_rejected THEN
        RAISE EXCEPTION
            'FAIL: Pending adjustment was accepted';
    END IF;
END $$;

-- Restore original dataset

ROLLBACK;

-- Verify rollback

SELECT
    (SELECT COUNT(*) FROM shipments)
        AS total_shipments,
    (SELECT COUNT(*) FROM revenue_adjustments)
        AS total_adjustments,
    (SELECT COUNT(*) FROM shipments
     WHERE pro_number = 'AUDITTEST01')
        AS remaining_test_shipments,
    (SELECT COUNT(*) FROM audit_logs
     WHERE old_values ->> 'pro_number' = 'AUDITTEST01'
        OR new_values ->> 'pro_number' = 'AUDITTEST01')
        AS remaining_test_audit_logs;