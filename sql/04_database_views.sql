-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- File: 04_database_views.sql
-- Purpose: Reusable operational and financial views
-- ==================================================

-- 1. Shipment overview

CREATE OR REPLACE VIEW vw_shipment_overview AS
SELECT
    s.shipment_id,
    s.pro_number,
    c.customer_name,
    ot.terminal_name AS origin_terminal,
    dt.terminal_name AS destination_terminal,
    s.shipment_date,
    s.delivery_date,
    s.shipment_status,
    COUNT(si.item_id) AS total_items,
    SUM(si.declared_pallet_count) AS total_pallets,
    SUM(si.declared_weight) AS total_declared_weight
FROM shipments s
JOIN customers c
    ON s.customer_id = c.customer_id
JOIN terminals ot
    ON s.origin_terminal_id = ot.terminal_id
JOIN terminals dt
    ON s.destination_terminal_id = dt.terminal_id
LEFT JOIN shipment_items si
    ON s.shipment_id = si.shipment_id
GROUP BY
    s.shipment_id,
    c.customer_name,
    ot.terminal_name,
    dt.terminal_name;


-- 2. Inspection discrepancy details

CREATE OR REPLACE VIEW vw_inspection_discrepancies AS
SELECT
    i.inspection_id,
    s.shipment_id,
    s.pro_number,
    si.item_id,
    si.item_description,
    e.first_name || ' ' || e.last_name
        AS inspector_name,
    i.inspection_date,
    si.declared_weight,
    i.verified_weight,
    i.verified_weight - si.declared_weight
        AS weight_difference,
    dc.class_code AS declared_class,
    vc.class_code AS verified_class,
    si.declared_length,
    i.verified_length,
    i.verified_weight <> si.declared_weight
        AS weight_discrepancy,
    i.verified_freight_class_id <>
        si.freight_class_id
        AS class_discrepancy,
    i.verified_length >= 84
        AS extreme_length_flag,
    i.verified_length >= 84
        AND si.declared_length < 84
        AS new_extreme_length_flag
FROM inspections i
JOIN shipment_items si
    ON i.item_id = si.item_id
JOIN shipments s
    ON si.shipment_id = s.shipment_id
JOIN employees e
    ON i.employee_id = e.employee_id
JOIN freight_classes dc
    ON si.freight_class_id = dc.freight_class_id
JOIN freight_classes vc
    ON i.verified_freight_class_id =
       vc.freight_class_id;


-- 3. Verified linear footage reporting

CREATE OR REPLACE VIEW vw_linear_footage_analysis AS
SELECT
    lm.measurement_id,
    s.shipment_id,
    s.pro_number,
    lm.physical_linear_feet,
    lm.total_shipment_weight,
    lm.weight_based_linear_feet,
    lm.billable_linear_feet,
    lm.billable_linear_feet >= 15
        AS qualifies_for_linear_charge,
    CASE
        WHEN lm.weight_based_linear_feet >
             lm.physical_linear_feet
            THEN 'Weight Based'
        WHEN lm.weight_based_linear_feet =
             lm.physical_linear_feet
            THEN 'Equal'
        ELSE 'Physical Measurement'
    END AS billing_basis,
    lm.measured_at
FROM shipment_linear_measurements lm
JOIN shipments s
    ON lm.shipment_id = s.shipment_id
WHERE lm.measurement_type = 'Verified';


-- 4. Revenue adjustment details

CREATE OR REPLACE VIEW vw_revenue_adjustment_details AS
SELECT
    ra.adjustment_id,
    s.shipment_id,
    s.pro_number,
    c.customer_name,
    t.terminal_name,
    ra.adjustment_type,
    ra.original_charge,
    ra.corrected_charge,
    ra.adjustment_amount,
    ra.adjustment_status,
    CASE
        WHEN ra.adjustment_amount > 0
            THEN 'Revenue Recovery'
        WHEN ra.adjustment_amount < 0
            THEN 'Customer Credit'
        ELSE 'No Financial Impact'
    END AS financial_impact,
    ra.created_at,
    ra.reviewed_at
FROM revenue_adjustments ra
LEFT JOIN inspections i
    ON ra.inspection_id = i.inspection_id
LEFT JOIN shipment_items si
    ON i.item_id = si.item_id
LEFT JOIN shipment_linear_measurements lm
    ON ra.measurement_id = lm.measurement_id
JOIN shipments s
    ON s.shipment_id = COALESCE(
        si.shipment_id, lm.shipment_id
    )
JOIN customers c
    ON s.customer_id = c.customer_id
JOIN terminals t
    ON s.origin_terminal_id = t.terminal_id;


-- 5. Terminal financial performance

CREATE OR REPLACE VIEW vw_terminal_revenue_performance AS
SELECT
    terminal_name,
    adjustment_status,
    COUNT(*) AS total_adjustments,
    SUM(GREATEST(adjustment_amount, 0))
        AS gross_recovery,
    SUM(GREATEST(-adjustment_amount, 0))
        AS customer_credits,
    SUM(adjustment_amount)
        AS net_adjustment
FROM vw_revenue_adjustment_details
GROUP BY terminal_name, adjustment_status;


-- 6. Executive revenue summary

CREATE OR REPLACE VIEW vw_executive_revenue_summary AS
SELECT
    adjustment_status,
    COUNT(*) AS total_adjustments,
    SUM(original_charge) AS original_charges,
    SUM(corrected_charge) AS corrected_charges,
    SUM(GREATEST(adjustment_amount, 0))
        AS gross_recovery,
    SUM(GREATEST(-adjustment_amount, 0))
        AS customer_credits,
    SUM(adjustment_amount)
        AS net_adjustment
FROM revenue_adjustments
GROUP BY adjustment_status;


-- 7. Consolidated view validation

SELECT
    'Shipment Overview' AS view_name,
    COUNT(*) AS total_records
FROM vw_shipment_overview

UNION ALL

SELECT
    'Inspection Discrepancies',
    COUNT(*)
FROM vw_inspection_discrepancies

UNION ALL

SELECT
    'Linear Footage Analysis',
    COUNT(*)
FROM vw_linear_footage_analysis

UNION ALL

SELECT
    'Revenue Adjustment Details',
    COUNT(*)
FROM vw_revenue_adjustment_details

UNION ALL

SELECT
    'Terminal Revenue Performance',
    COUNT(*)
FROM vw_terminal_revenue_performance

UNION ALL

SELECT
    'Executive Revenue Summary',
    COUNT(*)
FROM vw_executive_revenue_summary;
