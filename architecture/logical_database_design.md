# Logical Database Design

## 1. Overview

The LTL Freight Management and Revenue Recovery System
uses PostgreSQL to manage freight shipments, inspections,
pricing, billing adjustments and operational audit records.

The implemented database contains 12 relational tables
and 95 columns.

## 2. Entity Definitions

| Entity | Purpose |
|---|---|
| customers | Customer master data |
| terminals | Freight terminal information |
| employees | Employee and inspector records |
| shipments | Shipment-level operational records |
| shipment_items | Individual freight items and declared measurements |
| freight_classes | Freight classification reference data |
| freight_rates | Simulated freight classification pricing |
| inspections | Verified freight measurements and classifications |
| shipment_linear_measurements | Physical and weight-based linear footage |
| accessorial_rates | Configurable accessorial pricing |
| revenue_adjustments | Billing corrections and revenue recovery |
| audit_logs | Database change history |

## 3. Entity Relationships

- Customers to shipments: one-to-many.
- Terminals to employees: one-to-many.
- Terminals to shipments: origin and destination relationships.
- Shipments to shipment items: one-to-many.
- Freight classes to shipment items: one-to-many.
- Freight classes to freight rates: one-to-many.
- Shipment items to inspections: one-to-many.
- Employees to inspections: one-to-many.
- Freight classes to inspections: verified classification.
- Shipments to linear measurements: one-to-many.
- Employees to linear measurements: optional inspector relationship.
- Inspections to revenue adjustments: inspection-based corrections.
- Linear measurements to revenue adjustments: linear footage corrections.
- Freight rates to revenue adjustments: original and corrected pricing.
- Accessorial rates to revenue adjustments: accessorial pricing.
- Employees to revenue adjustments: review and approval relationship.
- Audit logs maintain independent database change records.

## 4. Business Rules

### Freight Weight and Classification

Declared freight measurements and classifications are
compared against verified inspection records to identify
potential billing discrepancies.

### Extreme Length

Freight measuring 84 inches or greater qualifies for
extreme length evaluation.

Accessorial pricing is configurable.

### Linear Footage

- Linear shipment threshold: 15 linear feet.
- Weight conversion: 1,000 pounds equals 1 linear foot.
- Billable linear footage is the greater of physical
  linear footage or weight-based linear footage.

PostgreSQL generated columns calculate weight-based
and billable linear footage automatically.

### Revenue Recovery

Revenue adjustment amount equals corrected charge
minus original charge.

Supported adjustment types:

- Reweigh
- Reclassification
- Weight and Class
- Extreme Length
- Linear Footage

Adjustment statuses:

- Pending
- Approved
- Rejected
- Applied

All pricing used in this project is synthetic and
does not represent proprietary carrier tariffs.

## 5. Database Integrity

- Primary key constraints
- Foreign key constraints
- Unique constraints
- Required field constraints
- Check constraints
- Generated columns
- Transaction management
- Adjustment review requirements

## 6. Validation Results

All nine initial database validation tests passed:

1. Required field validation
2. Duplicate prevention
3. Foreign key integrity
4. Freight classification validation
5. Extreme length threshold
6. Linear footage business rules
7. Primary key integrity
8. Generated linear footage
9. Revenue adjustment calculation

Temporary validation records were rolled back.

## 7. Architecture References

- database_erd.pgerd: Implemented relational database ERD.
- database_schema.png: Exported database table visualization.
- preliminary_database_erd.drawio: Original 10-table design.
- ../documentation/data_dictionary.csv: Column definitions.
- ../sql/01_create_schema.sql: Physical database implementation.
- ../tests/01_schema_validation.sql: Reproducible validation tests.

The PNG export does not display relationship lines.
The editable ERD and SQL schema contain the relationships.

## 8. Implementation Status

- Database schema: Complete
- Initial database validation: Complete
- Synthetic data generation: Pending
- Operational SQL analytics: Pending
- Automated billing safeguards: Pending
- Functions, procedures and triggers: Pending
- Security and performance optimization: Pending

## 9. Data Privacy

All operational records and pricing are synthetic.
No proprietary employer or customer data is used.

Author: Kaleb Dyess
