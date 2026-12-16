> **Architecture Status: Superseded**
>
> This document represents the original 10-table
> preliminary database architecture.
>
> The implemented design was expanded to 12 tables
> and 95 columns to support linear footage measurements,
> accessorial pricing and enhanced revenue recovery.
>
> Refer to `logical_database_design.md` and
> `database_erd.pgerd` for the implemented architecture.
# Preliminary Database Architecture

## Project Information

- Project: LTL Freight Management & Revenue Recovery System
- Author: Kaleb Dyess
- Date: December 8, 2026
- Version: 1.0
- Status: Preliminary Design
- Database: ltl_freight_db
- Database Management System: PostgreSQL 18

## 1. Architecture Overview

The proposed system uses a centralized relational database architecture to support LTL freight operations, shipment inspections, revenue recovery, and operational reporting.

PostgreSQL will serve as the primary database platform. Python will support synthetic data generation and ingestion, while SQL will support data management, business logic, reporting, and performance analysis.

The architecture will prioritize data integrity, security, maintainability, scalability, and reproducibility.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational database management |
| SQL | Database development and business logic |
| Python | Synthetic data generation and automation |
| pgAdmin 4 | Database administration and query execution |
| Visual Studio Code | Development and documentation |
| Git | Version control |
| GitHub | Repository management |
| Draw.io | Architecture and ERD development |

## 3. Proposed Database Entities

| Table | Purpose |
|---|---|
| customers | Stores customer master records |
| terminals | Stores service center information |
| employees | Stores employee and inspector records |
| shipments | Stores master shipment information |
| shipment_items | Stores individual freight item details |
| freight_classes | Stores freight classification reference data |
| freight_rates | Stores simulated freight pricing information |
| inspections | Stores verified freight inspection results |
| revenue_adjustments | Stores calculated billing adjustments and approval status |
| audit_logs | Stores designated database change history |

## 4. Preliminary Entity Relationships

- One customer can be associated with multiple shipments.
- One terminal can serve as the origin or destination for multiple shipments.
- One terminal can be associated with multiple employees.
- One shipment can contain multiple shipment items.
- One freight classification can be associated with multiple shipment items.
- One freight classification can be associated with multiple freight rates.
- One shipment can undergo multiple inspections.
- One employee can perform multiple inspections.
- One shipment item can have multiple item-level inspection records.
- One inspection can generate zero or more revenue adjustment records.
- Designated database operations can generate audit log records.

Detailed relationship cardinality, optionality, primary keys, and foreign keys will be finalized during the logical database design phase.

## 5. System Data Flow

1. Python generates synthetic customer, terminal, employee, shipment, and inspection data.
2. Generated data is validated before database ingestion.
3. Validated records are loaded into PostgreSQL.
4. Shipment information is compared against verified inspection results.
5. SQL business logic identifies freight discrepancies.
6. Simulated freight rates are used to calculate potential revenue adjustments.
7. Authorized users review and approve applicable adjustments.
8. SQL queries and database views generate operational reports.
9. Designated database changes are recorded for auditing purposes.

## 6. Database Design Standards

- Use lowercase snake_case naming conventions.
- Assign primary keys to all database tables.
- Implement foreign keys to enforce relational integrity.
- Apply NOT NULL, UNIQUE, and CHECK constraints where appropriate.
- Target Third Normal Form (3NF) where practical.
- Preserve original shipment information for historical comparison.
- Use appropriate numeric precision for monetary values.
- Implement indexes based on query requirements.
- Use transactions to maintain consistency during related database operations.
- Document database objects and business logic.

## 7. Preliminary Data Volume

| Entity | Target Records |
|---|---:|
| Customers | 500 |
| Terminals | 25 |
| Employees | 100 |
| Shipments | 10,000 |
| Shipment Items | 15,000 |
| Freight Classes | 18 |
| Freight Rates | Based on simulated pricing structure |
| Inspections | 3,000 |
| Revenue Adjustments | Approximately 1,500 |
| Audit Logs | Generated through designated database operations |

Record counts are preliminary targets and may be adjusted to maintain realistic relationships and business rules.

## 8. Security Architecture

The system will implement role-based access controls following the principle of least privilege.

Proposed database roles:

- Database Administrator: Database administration and maintenance.
- Inspector: Authorized shipment access and inspection recording.
- Billing Analyst: Revenue adjustment review and processing.
- Operations Manager: Operational reporting and performance analysis.
- Read-Only Analyst: Authorized reporting and analytical queries.

Database credentials and sensitive configuration information will not be committed to GitHub.

Role permissions will be finalized and tested during implementation.

## 9. Requirements Traceability

| Architecture Component | Supported Requirements |
|---|---|
| Master Data Tables | FR-001, FR-004 |
| Shipment Tables | FR-002, FR-003 |
| Inspection Records | FR-005, FR-006 |
| Revenue Adjustment Logic | FR-007, FR-008 |
| Reporting Queries and Views | FR-009, FR-010 |
| Audit Logging | FR-011 |
| Database Roles | FR-012 |
| Database Constraints | NFR-001 |
| Indexing Strategy | NFR-003 |
| Transaction Management | NFR-006 |

## 10. Architecture Constraints

- The database will operate within a local development environment.
- All operational data will be synthetic.
- Freight pricing will use simplified simulation models.
- No proprietary transportation systems will be accessed.
- External integrations and production deployment are outside the current project scope.

## 11. Next Phase

The next development phase will include:

- Detailed entity relationship diagram development
- Logical database modeling
- Database normalization
- Column and data type definitions
- Primary and foreign key assignments
- Database constraint definitions
- Physical SQL schema implementation

This document establishes the preliminary architecture and will be updated as technical design decisions are finalized.