-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- File: 05_database_functions.sql
-- Purpose: Reusable freight business calculations
-- ==================================================

-- 1. Calculate freight charges

CREATE OR REPLACE FUNCTION fn_freight_charge(
    p_weight NUMERIC,
    p_rate_per_cwt NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_weight <= 0 OR p_rate_per_cwt < 0 THEN
        RAISE EXCEPTION
            'Invalid freight weight or rate';
    END IF;

    RETURN ROUND(
        p_weight / 100 * p_rate_per_cwt, 2
    );
END;
$$;


-- 2. Calculate billable linear footage

CREATE OR REPLACE FUNCTION fn_billable_linear_feet(
    p_physical_feet NUMERIC,
    p_weight NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_physical_feet < 0 OR p_weight <= 0 THEN
        RAISE EXCEPTION
            'Invalid physical footage or weight';
    END IF;

    RETURN ROUND(
        GREATEST(
            p_physical_feet,
            p_weight / 1000.0
        ), 3
    );
END;
$$;


-- 3. Determine extreme length eligibility

CREATE OR REPLACE FUNCTION fn_is_extreme_length(
    p_length NUMERIC
)
RETURNS BOOLEAN
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_length <= 0 THEN
        RAISE EXCEPTION 'Invalid freight length';
    END IF;

    RETURN p_length >= 84;
END;
$$;


-- 4. Calculate linear footage charges

CREATE OR REPLACE FUNCTION fn_linear_footage_charge(
    p_billable_feet NUMERIC,
    p_rate NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_billable_feet < 0 OR p_rate < 0 THEN
        RAISE EXCEPTION
            'Invalid billable footage or rate';
    END IF;

    IF p_billable_feet >= 15 THEN
        RETURN ROUND(p_billable_feet * p_rate, 2);
    END IF;

    RETURN 0;
END;
$$;


-- 5. Calculate revenue adjustments

CREATE OR REPLACE FUNCTION fn_revenue_adjustment(
    p_original_charge NUMERIC,
    p_corrected_charge NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_original_charge < 0
        OR p_corrected_charge < 0 THEN
        RAISE EXCEPTION 'Invalid freight charge';
    END IF;

    RETURN ROUND(
        p_corrected_charge - p_original_charge,
        2
    );
END;
$$;


-- 6. Consolidated function validation

SELECT
    fn_freight_charge(2000, 23)
        AS freight_charge,

    fn_billable_linear_feet(16, 22000)
        AS billable_linear_feet,

    fn_is_extreme_length(84)
        AS extreme_length_eligible,

    fn_is_extreme_length(83)
        AS below_extreme_threshold,

    fn_linear_footage_charge(22, 25)
        AS linear_footage_charge,

    fn_linear_footage_charge(14, 25)
        AS below_linear_threshold,

    fn_revenue_adjustment(292, 460)
        AS revenue_recovery,

    fn_revenue_adjustment(460, 292)
        AS customer_credit;
