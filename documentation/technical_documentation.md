# LTL Freight Management & Revenue Recovery System
## Technical Documentation

**Author:** Kaleb Dyess
**Version:** 1.0
**Date:** December 2026
**Environment:** PostgreSQL 18

## 1. System Overview

The LTL Freight Management and Revenue Recovery System
is a relational database solution designed to support
less-than-truckload transportation operations, freight
auditing, billing accuracy, revenue recovery, and
operational reporting.

The system simulates freight management workflows using
synthetically generated transportation data.

## 2. Technology Stack

- PostgreSQL
- SQL and PL/pgSQL
- Python
- Psycopg
- Faker
- pgAdmin 4
- Visual Studio Code
- Git and GitHub
- Draw.io

## 3. System Architecture

The system consists of six functional layers:

1. Synthetic data generation and ingestion
2. Relational database storage
3. Freight auditing and business rule processing
4. Revenue adjustment and billing workflows
5. Operational analytics and reporting
6. Security, auditing, and performance optimization

## 4. Database Architecture

The database contains 12 relational tables:

- customers
- terminals
- employees
- shipments
- shipment_items
- freight_classes
- freight_rates
- inspections
- shipment_linear_measurements
- accessorial_rates
- revenue_adjustments
- audit_logs

The physical database design contains 95 columns,
primary and foreign keys, unique constraints,
check constraints, and generated columns.

## 5. Dataset

| Entity | Record Count |
|---|---:|
| Customers | 500 |
| Terminals | 25 |
| Employees | 100 |
| Freight classes | 18 |
| Shipments | 10,000 |
| Shipment items | 15,000 |
| Inspections | 3,000 |
| Linear measurements | 12,000 |
| Revenue adjustments | 2,212 |

All operational records are synthetic.

## 6. Freight Business Rules

### Weight and Classification

Declared shipment characteristics are compared
against verified inspection results to identify
potential billing discrepancies.

### Extreme Length

Freight measuring 84 inches or greater qualifies
for extreme length evaluation.

### Linear Footage

Shipments measuring 15 billable linear feet or
greater qualify for linear footage evaluation.

Weight-based linear footage is calculated as:

Total shipment weight / 1,000

Billable linear footage is the greater of physical
linear footage and weight-based linear footage.

### Revenue Adjustments

Adjustment amount is calculated as:

Corrected charge - Original charge

Pricing is simulated and does not represent actual
carrier tariffs or customer contracts.

## 7. Revenue Recovery Engine

The system supports five adjustment categories:

- Reweigh
- Reclassification
- Weight and Class
- Extreme Length
- Linear Footage

The generated dataset produced 2,212 potential
revenue adjustments totaling $337,944.30 in net
simulated billing adjustments.

Partial unique indexes prevent duplicate freight,
extreme length, and linear footage adjustments
against the same applicable source record.

## 8. Billing Workflow

Revenue adjustments support four statuses:

- Pending
- Approved
- Rejected
- Applied

Stored procedures support adjustment review and
application.

Pending adjustments cannot be applied without
prior approval.

Reviewer information and review timestamps are
maintained through database constraints and
billing procedures.

## 9. Reporting and Database Programming

The implemented system contains:

- 6 reporting views
- 5 reusable business functions
- 2 billing stored procedures
- 4 audit triggers

Reporting capabilities support freight discrepancies,
revenue recovery, and operational analysis.

## 10. Audit Logging

Audit triggers are configured on:

- shipments
- inspections
- shipment_linear_measurements
- revenue_adjustments

The audit system captures INSERT, UPDATE, and DELETE
operations, record identifiers, previous and updated
JSONB values, database users, and timestamps.

Shipment lifecycle auditing was behaviorally tested
for all three operation types.

## 11. Role-Based Access Control

Four database group roles were implemented:

### W&R Inspector

Supports authorized freight inspection and
measurement workflows.

### Billing Analyst

Supports authorized billing review and
adjustment application.

### Operations Manager

Supports operational oversight and audit review.

### Reporting Analyst

Supports read-only access to authorized reporting
resources.

Permissions follow least-privilege principles
within the simulated database environment.

## 12. Performance Optimization

B-tree indexes were implemented for shipment
customer lookups and inspection employee lookups.

| Query | Before | After | Reduction |
|---|---:|---:|---:|
| Shipment lookup | 1.020 ms | 0.117 ms | 88.5% |
| Inspection lookup | 0.619 ms | 0.058 ms | 90.6% |

Execution plans confirmed index-based access
following optimization.

These results represent individual benchmark runs.
The inspection benchmark returned zero matching
records and should not be interpreted as a
universal performance improvement.

## 13. Testing and Validation

Validation activities included:

- Schema and constraint validation
- Referential integrity testing
- Freight calculation validation
- Generated column validation
- Revenue adjustment calculations
- Role-based permission testing
- Index and execution plan analysis
- Consolidated system validation
- Shipment audit lifecycle testing
- Duplicate adjustment prevention
- Billing approval safeguards
- Transaction rollback verification

The consolidated system validation returned
20 out of 20 passing checks.

## 14. Data Security and Privacy

All operational data was generated synthetically.

No proprietary carrier records, actual customer
information, or confidential employer data is used.

Database credentials are maintained separately
from source code using environment variables.

## 15. System Limitations

- Freight pricing uses simplified simulated rates.
- Physical linear footage is supplied as input.
- The system does not implement a complete
  commercial carrier tariff engine.
- No live transportation management system
  integration is implemented.
- Performance testing uses a limited synthetic
  workload.
- Security and behavioral testing cover defined
  scenarios rather than every production condition.
- Production deployment would require additional
  security, concurrency, and integration testing.

## 16. Future Enhancements

- Power BI executive reporting
- Automated freight invoice reconciliation
- Transportation management application
- EDI trading partner integration
- ERP and WMS integration
- REST API connectivity
- Transportation network optimization

## 17. Conclusion

The system demonstrates relational database
engineering, transportation business knowledge,
freight auditing, financial reconciliation,
SQL programming, database security, performance
optimization, and technical documentation.

It establishes a foundation for subsequent
supply chain systems and analytics projects.