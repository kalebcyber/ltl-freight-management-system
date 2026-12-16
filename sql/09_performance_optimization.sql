-- LTL Freight Management & Revenue Recovery System
-- Performance Optimization
-- Author: Kaleb Dyess

-- 1. Update database statistics

ANALYZE;

-- 2. Baseline shipment lookup

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM shipments
WHERE customer_id = 100;

-- 3. Baseline inspection lookup

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM inspections
WHERE employee_id = 25;

-- 4. Baseline revenue adjustment lookup

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM revenue_adjustments
WHERE adjustment_type = 'Extreme Length';

-- 5. Create performance indexes

CREATE INDEX IF NOT EXISTS idx_shipments_customer_id
ON shipments (customer_id);

CREATE INDEX IF NOT EXISTS idx_inspections_employee_id
ON inspections (employee_id);

-- 6. Refresh database statistics

ANALYZE shipments;
ANALYZE inspections;

-- 7. Verify created indexes

SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname IN (
      'idx_shipments_customer_id',
      'idx_inspections_employee_id'
  )
ORDER BY tablename;

-- 8. Post-index shipment lookup

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM shipments
WHERE customer_id = 100;

-- 9. Post-index inspection lookup

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM inspections
WHERE employee_id = 25;