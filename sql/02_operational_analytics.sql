-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- File: 02_operational_analytics.sql
-- Purpose: Freight operations and W&R analytics
-- ==================================================


-- 1. Shipment volume by status

SELECT
    shipment_status,
    COUNT(*) AS total_shipments,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM shipments
GROUP BY shipment_status
ORDER BY total_shipments DESC;


-- 2. Monthly shipment volume and growth

WITH monthly_volume AS (
    SELECT
        DATE_TRUNC('month', shipment_date)::DATE
            AS shipment_month,
        COUNT(*) AS total_shipments
    FROM shipments
    GROUP BY 1
),
monthly_comparison AS (
    SELECT
        *,
        LAG(total_shipments) OVER (
            ORDER BY shipment_month
        ) AS previous_month
    FROM monthly_volume
)
SELECT
    *,
    ROUND(
        (total_shipments - previous_month) * 100.0
        / NULLIF(previous_month, 0),
        2
    ) AS growth_percentage
FROM monthly_comparison
ORDER BY shipment_month;


-- 3. Top 10 customers by shipment volume

SELECT
    c.customer_name,
    COUNT(s.shipment_id) AS total_shipments
FROM customers c
JOIN shipments s
    ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_shipments DESC
LIMIT 10;


-- 4. Terminal shipment volume

SELECT
    t.terminal_code,
    t.terminal_name,
    COUNT(s.shipment_id) AS outbound_shipments,
    COUNT(*) FILTER (
        WHERE s.shipment_status = 'Delivered'
    ) AS delivered_shipments
FROM terminals t
JOIN shipments s
    ON t.terminal_id = s.origin_terminal_id
GROUP BY t.terminal_id, t.terminal_code,
         t.terminal_name
ORDER BY outbound_shipments DESC;


-- 5. Weight discrepancy analysis

SELECT
    s.pro_number,
    si.item_id,
    si.item_description,
    si.declared_weight,
    i.verified_weight,
    i.verified_weight - si.declared_weight
        AS weight_difference,
    ROUND(
        (i.verified_weight - si.declared_weight)
        * 100.0 / si.declared_weight,
        2
    ) AS discrepancy_percentage
FROM inspections i
JOIN shipment_items si
    ON i.item_id = si.item_id
JOIN shipments s
    ON si.shipment_id = s.shipment_id
WHERE i.verified_weight <> si.declared_weight
ORDER BY ABS(
    i.verified_weight - si.declared_weight
) DESC;


-- 6. Freight classification discrepancies

SELECT
    s.pro_number,
    si.item_id,
    si.item_description,
    dc.class_code AS declared_class,
    vc.class_code AS verified_class,
    vc.class_code - dc.class_code
        AS class_difference
FROM inspections i
JOIN shipment_items si
    ON i.item_id = si.item_id
JOIN shipments s
    ON si.shipment_id = s.shipment_id
JOIN freight_classes dc
    ON si.freight_class_id = dc.freight_class_id
JOIN freight_classes vc
    ON i.verified_freight_class_id =
       vc.freight_class_id
WHERE dc.class_code <> vc.class_code
ORDER BY ABS(
    vc.class_code - dc.class_code
) DESC;


-- 7. Extreme length freight detection
-- Business rule: length >= 84 inches

SELECT
    s.pro_number,
    si.item_id,
    si.item_description,
    si.declared_length,
    i.verified_length,
    CASE
        WHEN si.declared_length < 84
            THEN 'New Extreme Length'
        ELSE 'Previously Declared'
    END AS detection_status
FROM inspections i
JOIN shipment_items si
    ON i.item_id = si.item_id
JOIN shipments s
    ON si.shipment_id = s.shipment_id
WHERE i.verified_length >= 84
ORDER BY i.verified_length DESC;


-- 8. Linear footage analysis
-- 1,000 pounds = 1 linear foot
-- Use the greater physical or weight-based value
-- Threshold: 15 billable linear feet

SELECT
    s.pro_number,
    lm.physical_linear_feet,
    lm.total_shipment_weight,
    lm.weight_based_linear_feet,
    lm.billable_linear_feet,
    CASE
        WHEN lm.weight_based_linear_feet >
             lm.physical_linear_feet
            THEN 'Weight Based'
        WHEN lm.weight_based_linear_feet =
             lm.physical_linear_feet
            THEN 'Equal'
        ELSE 'Physical Measurement'
    END AS billing_basis
FROM shipment_linear_measurements lm
JOIN shipments s
    ON lm.shipment_id = s.shipment_id
WHERE lm.measurement_type = 'Verified'
    AND lm.billable_linear_feet >= 15
ORDER BY lm.billable_linear_feet DESC;


-- 9. W&R inspector performance

WITH inspector_metrics AS (
    SELECT
        e.employee_id,
        e.first_name || ' ' || e.last_name
            AS inspector_name,
        t.terminal_name,
        COUNT(i.inspection_id)
            AS total_inspections,
        COUNT(*) FILTER (
            WHERE i.verified_weight <>
                  si.declared_weight
            OR i.verified_freight_class_id <>
               si.freight_class_id
            OR i.verified_length <>
               si.declared_length
            OR i.verified_width <>
               si.declared_width
            OR i.verified_height <>
               si.declared_height
            OR i.verified_pallet_count <>
               si.declared_pallet_count
        ) AS discrepancies_found
    FROM employees e
    JOIN terminals t
        ON e.terminal_id = t.terminal_id
    JOIN inspections i
        ON e.employee_id = i.employee_id
    JOIN shipment_items si
        ON i.item_id = si.item_id
    GROUP BY e.employee_id, e.first_name,
             e.last_name, t.terminal_name
)
SELECT
    *,
    ROUND(
        discrepancies_found * 100.0
        / NULLIF(total_inspections, 0),
        2
    ) AS discrepancy_detection_rate,
    DENSE_RANK() OVER (
        ORDER BY discrepancies_found DESC
    ) AS discrepancy_rank
FROM inspector_metrics
ORDER BY discrepancy_rank;


-- 10. Potential freight revenue adjustments
-- Simplified synthetic pricing per hundredweight

WITH freight_charges AS (
    SELECT
        s.pro_number,
        i.inspection_id,
        si.item_id,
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
    JOIN freight_rates dr
        ON si.freight_class_id =
           dr.freight_class_id
        AND dr.effective_date <= s.shipment_date
        AND (
            dr.expiration_date IS NULL
            OR dr.expiration_date > s.shipment_date
        )
    JOIN freight_rates vr
        ON i.verified_freight_class_id =
           vr.freight_class_id
        AND vr.effective_date <= s.shipment_date
        AND (
            vr.expiration_date IS NULL
            OR vr.expiration_date > s.shipment_date
        )
)
SELECT
    *,
    corrected_charge - original_charge
        AS potential_adjustment
FROM freight_charges
WHERE corrected_charge <> original_charge
ORDER BY potential_adjustment DESC;


-- 11. Consolidated W&R operational summary

SELECT
    (SELECT COUNT(*) FROM shipments)
        AS total_shipments,

    (SELECT COUNT(*) FROM shipment_items)
        AS total_freight_items,

    (SELECT COUNT(*) FROM inspections)
        AS total_inspections,

    (
        SELECT COUNT(*)
        FROM inspections i
        JOIN shipment_items si
            ON i.item_id = si.item_id
        WHERE i.verified_weight <>
              si.declared_weight
    ) AS weight_discrepancies,

    (
        SELECT COUNT(*)
        FROM inspections i
        JOIN shipment_items si
            ON i.item_id = si.item_id
        WHERE i.verified_freight_class_id <>
              si.freight_class_id
    ) AS class_discrepancies,

    (
        SELECT COUNT(*)
        FROM inspections i
        JOIN shipment_items si
            ON i.item_id = si.item_id
        WHERE i.verified_length >= 84
            AND si.declared_length < 84
    ) AS new_extreme_length_detections,

    (
        SELECT COUNT(*)
        FROM shipment_linear_measurements
        WHERE measurement_type = 'Verified'
            AND billable_linear_feet >= 15
    ) AS verified_linear_footage_shipments;
