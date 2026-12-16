# Business Requirements

## 1. Project Overview

The LTL Freight Management and Revenue Recovery System
is designed to support less-than-truckload transportation
operations, freight auditing, billing accuracy and
revenue recovery.

The system centralizes shipment information, freight
inspections, pricing and billing adjustments within
a PostgreSQL relational database.

## 2. Business Objectives

- Centralize freight and shipment information.
- Improve shipment data accuracy.
- Identify weight and classification discrepancies.
- Detect extreme length and linear footage shipments.
- Calculate potential revenue recovery.
- Reduce revenue leakage caused by inaccurate billing.
- Monitor terminal and inspector performance.
- Support operational and management reporting.
- Maintain database integrity and accountability.

## 3. Functional Requirements

### FR-01: Customer and Terminal Management

- Maintain customer master data.
- Maintain terminal locations and identifiers.
- Associate employees with freight terminals.

### FR-02: Shipment Management

- Maintain unique PRO numbers.
- Record shipment origin and destination.
- Track shipment and delivery dates.
- Maintain shipment status.
- Record freight items, pallet counts, dimensions,
  declared weight and freight classification.

### FR-03: Freight Inspection Management

- Record verified freight weight and dimensions.
- Record verified pallet counts and classification.
- Associate inspections with responsible employees.
- Identify discrepancies between declared and
  verified shipment information.

### FR-04: Extreme Length Detection

- Identify freight measuring 84 inches or greater.
- Support configurable extreme length charges.
- Calculate potential accessorial revenue recovery.

### FR-05: Linear Footage Management

- Record physical shipment linear footage.
- Record total shipment weight.
- Convert every 1,000 pounds into one linear foot.
- Calculate billable linear footage using the greater
  of physical or weight-based linear footage.
- Identify shipments meeting the 15-linear-foot
  threshold.
- Support configurable linear footage pricing.

### FR-06: Freight Pricing

- Maintain freight classification rates.
- Maintain accessorial rates.
- Support effective and expiration dates.
- Support flat-rate and per-linear-foot charges.
- Use synthetic pricing for all calculations.

### FR-07: Revenue Recovery

- Calculate original and corrected freight charges.
- Calculate the difference between both charges.
- Support the following adjustment types:
  - Reweigh
  - Reclassification
  - Weight and Class
  - Extreme Length
  - Linear Footage
- Track adjustment review and approval status.
- Prevent duplicate billing adjustments.
- Maintain adjustment history.

### FR-08: Operational Reporting

- Report freight inspection activity.
- Analyze weight and classification discrepancies.
- Calculate potential and approved revenue recovery.
- Monitor terminal performance.
- Monitor employee inspection performance.
- Identify extreme length and linear footage trends.

### FR-09: Database Auditing

- Record database insert, update and delete activity
  for designated operational tables.
- Maintain previous and updated record values.
- Record responsible database users and timestamps.

### FR-10: Synthetic Data Management

- Generate 10,000 synthetic freight shipments.
- Generate associated customers, terminals, employees,
  freight items, inspections and pricing records.
- Import synthetic data using Python and SQL.
- Validate imported records and relationships.

## 4. Non-Functional Requirements

### NFR-01: Data Integrity

- Primary and foreign key constraints.
- Unique and required field constraints.
- Business rule validation.
- Transaction management.

### NFR-02: Database Security

- Role-based database permissions.
- Least-privilege access.
- Restricted administrative operations.
- Database activity auditing.

### NFR-03: Performance

- Appropriate database indexing.
- Efficient SQL queries.
- Query execution plan analysis.
- Support for operational reporting workloads.

### NFR-04: Maintainability

- Organized SQL and Python source files.
- Reusable database functions and procedures.
- Documented database architecture.
- Reproducible validation scripts.
- Professional GitHub documentation.

### NFR-05: Data Privacy

- Use exclusively synthetic operational data.
- Exclude proprietary employer and customer records.
- Exclude confidential freight pricing and tariffs.
- Protect database credentials.

## 5. Business Rules

| Rule | Requirement |
|---|---|
| BR-01 | Each shipment must have a unique PRO number. |
| BR-02 | Extreme length threshold is 84 inches. |
| BR-03 | Linear shipment threshold is 15 linear feet. |
| BR-04 | 1,000 pounds equals one weight-based linear foot. |
| BR-05 | Billable linear footage uses the greater of physical or weight-based footage. |
| BR-06 | Revenue adjustment equals corrected charge minus original charge. |
| BR-07 | Verified linear measurements require an employee identifier. |
| BR-08 | Reviewed adjustments require reviewer information and a review timestamp. |
| BR-09 | Billing adjustments must use appropriate pricing and verified supporting records. |
| BR-10 | Duplicate billing adjustments must be prevented. |

## 6. Project Success Criteria

- Functional 12-table PostgreSQL database.
- Successful import of 10,000 synthetic shipments.
- Accurate freight discrepancy detection.
- Accurate revenue recovery calculations.
- Functional SQL views, functions, procedures and triggers.
- Database security and performance optimization.
- Successful integrity and business rule testing.
- Complete architecture and technical documentation.
- Professional GitHub portfolio presentation.

## 7. Project Scope and Limitations

This system is a simulated LTL freight management
environment designed to demonstrate supply chain
systems and database engineering competencies.

Freight pricing is simplified and configurable.
Physical linear footage is supplied as measurement
data rather than calculated through trailer loading
optimization.

These requirements describe the intended final system.
Implementation and testing status are tracked separately
in the project documentation.

Author: Kaleb Dyess
