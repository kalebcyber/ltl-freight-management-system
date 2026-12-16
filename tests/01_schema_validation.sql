-- PROJECT 01: LTL Freight Management System
-- Schema Validation and Business Rule Testing
-- Author: Kaleb Dyess

BEGIN;

DO $$
DECLARE
    v_customer_id INTEGER;
    v_origin_id INTEGER;
    v_destination_id INTEGER;
    v_shipment_id INTEGER;
    v_measurement_id INTEGER;
    v_rate_id INTEGER;
    v_weight_lf NUMERIC;
    v_billable_lf NUMERIC;
    v_adjustment NUMERIC;
    v_test RECORD;

BEGIN

    -- TEST 01: Required field validation
    BEGIN
        INSERT INTO customers
            (customer_name, city, state)
        VALUES
            (NULL, 'Racine', 'WI');

        RAISE EXCEPTION 'FAIL: Required field validation';

    EXCEPTION
        WHEN not_null_violation THEN
            RAISE NOTICE 'PASS 01: Required field validation';
    END;

    -- TEST 02: Duplicate prevention
    BEGIN
        INSERT INTO terminals
            (terminal_code, terminal_name, city, state)
        VALUES
            ('VAL01', 'Validation A', 'Racine', 'WI'),
            ('VAL01', 'Validation B', 'Chicago', 'IL');

        RAISE EXCEPTION 'FAIL: Duplicate prevention';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS 02: Duplicate prevention';
    END;

    -- TEST 03: Foreign key integrity
    BEGIN
        INSERT INTO employees
            (terminal_id, first_name, last_name,
             job_title, hire_date)
        VALUES
            (-1, 'Test', 'Employee',
             'Inspector', CURRENT_DATE);

        RAISE EXCEPTION 'FAIL: Foreign key integrity';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS 03: Foreign key integrity';
    END;

    -- TEST 04: Freight classification validation
    BEGIN
        INSERT INTO freight_classes
            (class_code, class_description)
        VALUES
            (600, 'Invalid freight class');

        RAISE EXCEPTION 'FAIL: Freight classification';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS 04: Freight classification';
    END;

    -- TEST 05: Extreme length threshold
    FOR v_test IN
        SELECT *
        FROM (VALUES
            (48.00, FALSE),
            (83.99, FALSE),
            (84.00, TRUE),
            (96.00, TRUE),
            (120.00, TRUE)
        ) AS t(length_inches, expected)
    LOOP
        IF (v_test.length_inches >= 84)
            IS DISTINCT FROM v_test.expected THEN
            RAISE EXCEPTION 'FAIL: Extreme length threshold';
        END IF;
    END LOOP;

    RAISE NOTICE 'PASS 05: Extreme length threshold';

    -- TEST 06: Linear footage business rules
    FOR v_test IN
        SELECT *
        FROM (VALUES
            (16.00, 8000.00, 16.00, TRUE),
            (12.00, 17000.00, 17.00, TRUE),
            (16.00, 22000.00, 22.00, TRUE),
            (12.00, 10000.00, 12.00, FALSE),
            (15.00, 15000.00, 15.00, TRUE)
        ) AS t(physical_lf, weight_lbs,
               expected_lf, expected_linear)
    LOOP
        IF GREATEST(
            v_test.physical_lf,
            v_test.weight_lbs / 1000.0
        ) IS DISTINCT FROM v_test.expected_lf THEN
            RAISE EXCEPTION 'FAIL: Billable linear footage';
        END IF;

        IF (v_test.expected_lf >= 15)
            IS DISTINCT FROM v_test.expected_linear THEN
            RAISE EXCEPTION 'FAIL: Linear shipment threshold';
        END IF;
    END LOOP;

    RAISE NOTICE 'PASS 06: Linear footage business rules';

    -- Create temporary validation records

    INSERT INTO customers
        (customer_name, city, state)
    VALUES
        ('Validation Customer', 'Racine', 'WI')
    RETURNING customer_id INTO v_customer_id;

    INSERT INTO terminals
        (terminal_code, terminal_name, city, state)
    VALUES
        ('VAL01', 'Validation Origin', 'Racine', 'WI')
    RETURNING terminal_id INTO v_origin_id;

    INSERT INTO terminals
        (terminal_code, terminal_name, city, state)
    VALUES
        ('VAL02', 'Validation Destination', 'Chicago', 'IL')
    RETURNING terminal_id INTO v_destination_id;

    -- TEST 07: Primary key integrity
    BEGIN
        INSERT INTO customers
            (customer_id, customer_name, city, state)
        OVERRIDING SYSTEM VALUE
        VALUES
            (v_customer_id, 'Duplicate Customer',
             'Racine', 'WI');

        RAISE EXCEPTION 'FAIL: Primary key integrity';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS 07: Primary key integrity';
    END;

    INSERT INTO shipments
        (pro_number, customer_id, origin_terminal_id,
         destination_terminal_id, shipment_date)
    VALUES
        ('9999999999', v_customer_id, v_origin_id,
         v_destination_id, CURRENT_DATE)
    RETURNING shipment_id INTO v_shipment_id;

    -- TEST 08: Generated linear footage columns

    INSERT INTO shipment_linear_measurements
        (shipment_id, measurement_type,
         physical_linear_feet, total_shipment_weight)
    VALUES
        (v_shipment_id, 'Declared', 16.00, 22000.00)
    RETURNING measurement_id,
              weight_based_linear_feet,
              billable_linear_feet
    INTO v_measurement_id, v_weight_lf, v_billable_lf;

    IF v_weight_lf IS DISTINCT FROM 22.00
        OR v_billable_lf IS DISTINCT FROM 22.00 THEN
        RAISE EXCEPTION 'FAIL: Generated linear footage';
    END IF;

    RAISE NOTICE 'PASS 08: Generated linear footage';

    -- TEST 09: Revenue adjustment calculation
    -- Synthetic accessorial rate for testing only

    INSERT INTO accessorial_rates
        (accessorial_type, charge_method,
         charge_rate, effective_date)
    VALUES
        ('Linear Footage', 'Per Linear Foot',
         25.00, CURRENT_DATE)
    RETURNING accessorial_rate_id INTO v_rate_id;

    INSERT INTO revenue_adjustments
        (measurement_id, accessorial_rate_id,
         adjustment_type, original_charge,
         corrected_charge)
    VALUES
        (v_measurement_id, v_rate_id,
         'Linear Footage', 0.00,
         v_billable_lf * 25.00)
    RETURNING adjustment_amount INTO v_adjustment;

    IF v_adjustment IS DISTINCT FROM 550.00 THEN
        RAISE EXCEPTION 'FAIL: Revenue adjustment';
    END IF;

    RAISE NOTICE 'PASS 09: Revenue adjustment calculation';

    RAISE NOTICE 'ALL 9 VALIDATION TESTS PASSED';

END;
$$;

-- Remove temporary validation records
ROLLBACK;