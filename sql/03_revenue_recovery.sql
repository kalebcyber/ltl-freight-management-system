-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- File: 03_revenue_recovery.sql
-- Purpose: Automated revenue recovery
-- ==================================================

-- Prevent duplicate weight and classification adjustments

CREATE UNIQUE INDEX IF NOT EXISTS
    uq_freight_adjustment_inspection
ON revenue_adjustments (inspection_id)
WHERE adjustment_type IN (
    'Reweigh',
    'Reclassification',
    'Weight and Class'
);

-- Prevent duplicate extreme length adjustments

CREATE UNIQUE INDEX IF NOT EXISTS
    uq_extreme_length_adjustment
ON revenue_adjustments (inspection_id)
WHERE adjustment_type = 'Extreme Length';

-- Prevent duplicate linear footage adjustments

CREATE UNIQUE INDEX IF NOT EXISTS
    uq_linear_footage_adjustment
ON revenue_adjustments (measurement_id)
WHERE adjustment_type = 'Linear Footage';

-- 4. Generate weight and classification adjustments

WITH freight_calculations AS (
    SELECT
        i.inspection_id,
        dr.rate_id AS original_rate_id,
        vr.rate_id AS corrected_rate_id,

        CASE
            WHEN i.verified_weight <> si.declared_weight
                AND i.verified_freight_class_id <>
                    si.freight_class_id
                THEN 'Weight and Class'

            WHEN i.verified_weight <> si.declared_weight
                THEN 'Reweigh'

            ELSE 'Reclassification'
        END AS adjustment_type,

        ROUND(
            si.declared_weight / 100
            * dr.rate_per_cwt, 2
        ) AS original_charge,

        ROUND(
            i.verified_weight / 100
            * vr.rate_per_cwt, 2
        ) AS corrected_charge

    FROM inspections i

    JOIN shipment_items si
        ON i.item_id = si.item_id

    JOIN shipments s
        ON si.shipment_id = s.shipment_id

    JOIN LATERAL (
        SELECT rate_id, rate_per_cwt
        FROM freight_rates
        WHERE freight_class_id = si.freight_class_id
            AND effective_date <= s.shipment_date
            AND (
                expiration_date IS NULL
                OR expiration_date > s.shipment_date
            )
        ORDER BY effective_date DESC
        LIMIT 1
    ) dr ON TRUE

    JOIN LATERAL (
        SELECT rate_id, rate_per_cwt
        FROM freight_rates
        WHERE freight_class_id =
              i.verified_freight_class_id
            AND effective_date <= s.shipment_date
            AND (
                expiration_date IS NULL
                OR expiration_date > s.shipment_date
            )
        ORDER BY effective_date DESC
        LIMIT 1
    ) vr ON TRUE

    WHERE i.verified_weight <> si.declared_weight
        OR i.verified_freight_class_id <>
           si.freight_class_id
)

INSERT INTO revenue_adjustments (
    inspection_id,
    original_rate_id,
    corrected_rate_id,
    adjustment_type,
    original_charge,
    corrected_charge,
    adjustment_status
)
SELECT
    inspection_id,
    original_rate_id,
    corrected_rate_id,
    adjustment_type,
    original_charge,
    corrected_charge,
    'Pending'
FROM freight_calculations
WHERE corrected_charge <> original_charge
ON CONFLICT DO NOTHING;


-- 5. Validate generated freight adjustments

SELECT
    adjustment_type,
    COUNT(*) AS total_adjustments,
    SUM(original_charge) AS original_revenue,
    SUM(corrected_charge) AS corrected_revenue,

    SUM(
        CASE WHEN adjustment_amount > 0
            THEN adjustment_amount ELSE 0
        END
    ) AS potential_recovery,

    SUM(
        CASE WHEN adjustment_amount < 0
            THEN ABS(adjustment_amount) ELSE 0
        END
    ) AS potential_credits,

    SUM(adjustment_amount) AS net_adjustment

FROM revenue_adjustments
GROUP BY adjustment_type
ORDER BY net_adjustment DESC;

-- 6. Generate extreme length and linear footage adjustments

BEGIN;

-- Serialize adjustment writes during this batch
LOCK TABLE revenue_adjustments
IN SHARE ROW EXCLUSIVE MODE;


-- Extreme Length
-- Threshold: 84 inches
-- Simulated flat charge, once per shipment

WITH extreme_length_candidates AS (
    SELECT DISTINCT ON (s.shipment_id)
        s.shipment_id,
        i.inspection_id,
        ar.accessorial_rate_id,
        ar.charge_rate
    FROM inspections i

    JOIN shipment_items si
        ON i.item_id = si.item_id

    JOIN shipments s
        ON si.shipment_id = s.shipment_id

    JOIN LATERAL (
        SELECT accessorial_rate_id, charge_rate
        FROM accessorial_rates
        WHERE accessorial_type = 'Extreme Length'
            AND charge_method = 'Flat Rate'
            AND effective_date <= s.shipment_date
            AND (
                expiration_date IS NULL
                OR expiration_date > s.shipment_date
            )
        ORDER BY effective_date DESC
        LIMIT 1
    ) ar ON TRUE

    WHERE i.verified_length >= 84
        AND si.declared_length < 84

        -- Exclude shipments already declared extreme
        AND NOT EXISTS (
            SELECT 1
            FROM shipment_items existing_item
            WHERE existing_item.shipment_id =
                  s.shipment_id
                AND existing_item.declared_length >= 84
        )

    ORDER BY s.shipment_id,
             i.verified_length DESC,
             i.inspection_id
)

INSERT INTO revenue_adjustments (
    inspection_id,
    accessorial_rate_id,
    adjustment_type,
    original_charge,
    corrected_charge,
    adjustment_status
)
SELECT
    el.inspection_id,
    el.accessorial_rate_id,
    'Extreme Length',
    0,
    el.charge_rate,
    'Pending'
FROM extreme_length_candidates el

WHERE el.charge_rate > 0
    AND NOT EXISTS (
        SELECT 1
        FROM revenue_adjustments ra
        JOIN inspections i
            ON ra.inspection_id = i.inspection_id
        JOIN shipment_items si
            ON i.item_id = si.item_id
        WHERE ra.adjustment_type = 'Extreme Length'
            AND si.shipment_id = el.shipment_id
    )

ON CONFLICT DO NOTHING;


-- 7. Generate linear footage adjustments
-- Threshold: 15 billable linear feet
-- Billable footage calculated by PostgreSQL

WITH latest_measurements AS (
    SELECT DISTINCT ON (
        shipment_id, measurement_type
    )
        measurement_id,
        shipment_id,
        measurement_type,
        billable_linear_feet
    FROM shipment_linear_measurements
    ORDER BY shipment_id,
             measurement_type,
             measured_at DESC,
             measurement_id DESC
),

linear_calculations AS (
    SELECT
        s.shipment_id,
        v.measurement_id,
        ar.accessorial_rate_id,

        CASE
            WHEN d.billable_linear_feet >= 15
                THEN ROUND(
                    d.billable_linear_feet
                    * ar.charge_rate, 2
                )
            ELSE 0
        END AS original_charge,

        CASE
            WHEN v.billable_linear_feet >= 15
                THEN ROUND(
                    v.billable_linear_feet
                    * ar.charge_rate, 2
                )
            ELSE 0
        END AS corrected_charge

    FROM latest_measurements v

    JOIN latest_measurements d
        ON v.shipment_id = d.shipment_id
        AND d.measurement_type = 'Declared'

    JOIN shipments s
        ON v.shipment_id = s.shipment_id

    JOIN LATERAL (
        SELECT accessorial_rate_id, charge_rate
        FROM accessorial_rates
        WHERE accessorial_type = 'Linear Footage'
            AND charge_method = 'Per Linear Foot'
            AND effective_date <= s.shipment_date
            AND (
                expiration_date IS NULL
                OR expiration_date > s.shipment_date
            )
        ORDER BY effective_date DESC
        LIMIT 1
    ) ar ON TRUE

    WHERE v.measurement_type = 'Verified'
)

INSERT INTO revenue_adjustments (
    measurement_id,
    accessorial_rate_id,
    adjustment_type,
    original_charge,
    corrected_charge,
    adjustment_status
)
SELECT
    lc.measurement_id,
    lc.accessorial_rate_id,
    'Linear Footage',
    lc.original_charge,
    lc.corrected_charge,
    'Pending'
FROM linear_calculations lc

WHERE lc.corrected_charge <> lc.original_charge
    AND NOT EXISTS (
        SELECT 1
        FROM revenue_adjustments ra
        JOIN shipment_linear_measurements lm
            ON ra.measurement_id = lm.measurement_id
        WHERE ra.adjustment_type = 'Linear Footage'
            AND lm.shipment_id = lc.shipment_id
    )

ON CONFLICT DO NOTHING;

COMMIT;


-- 8. Consolidated revenue recovery report

SELECT
    COALESCE(
        adjustment_type, 'GRAND TOTAL'
    ) AS adjustment_type,

    COUNT(*) AS total_adjustments,

    SUM(original_charge) AS original_charges,

    SUM(corrected_charge) AS corrected_charges,

    SUM(
        GREATEST(adjustment_amount, 0)
    ) AS potential_recovery,

    SUM(
        GREATEST(-adjustment_amount, 0)
    ) AS potential_credits,

    SUM(adjustment_amount) AS net_adjustment

FROM revenue_adjustments
WHERE adjustment_status = 'Pending'
GROUP BY ROLLUP (adjustment_type)
ORDER BY
    GROUPING(adjustment_type),
    net_adjustment DESC;
