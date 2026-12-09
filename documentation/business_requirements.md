# Business and Functional Requirements

## Project Information

- Project: LTL Freight Management & Revenue Recovery System
- Author: Kaleb Dyess
- Date: December 8, 2026
- Version: 1.0
- Status: Draft

## 1. Business Background

This project represents a fictional Less-Than-Truckload (LTL) transportation company operating across multiple service centers. The company transports freight for commercial customers and relies on accurate shipment information, freight classifications, weight measurements, and billing processes to maintain operational efficiency and profitability.

The proposed system centralizes shipment, inspection, and revenue recovery data within a PostgreSQL relational database.

## 2. Problem Statement

Inaccurate shipment weights, incorrect freight classifications, and inconsistent billing information can result in revenue loss, operational inefficiencies, and customer billing disputes.

Without a centralized system, identifying discrepancies, tracking inspections, and measuring revenue recovery performance can require significant manual effort.

The proposed database will provide a structured and reliable method for identifying, documenting, and analyzing these discrepancies.

## 3. Business Objectives

- Centralize freight and inspection records.
- Identify shipment weight and classification discrepancies.
- Calculate potential revenue recovery.
- Improve shipment and billing data accuracy.
- Monitor terminal and inspector performance.
- Support operational and management reporting.
- Maintain an auditable history of revenue adjustments.

## 4. Stakeholders

| Stakeholder | Business Responsibility |
|---|---|
| W&R Inspectors | Inspect shipments and document discrepancies. |
| Terminal Managers | Monitor service center performance. |
| Billing Department | Review and process billing adjustments. |
| Operations Management | Evaluate operational efficiency and revenue recovery. |
| Systems Analysts | Maintain data quality and support system improvements. |
| Database Administrators | Manage database security, availability, and performance. |

## 5. Functional Requirements

- FR-001: Maintain customer, employee, and terminal records.
- FR-002: Store shipments using unique PRO numbers.
- FR-003: Record shipment items, declared weights, dimensions, and freight classifications.
- FR-004: Maintain freight classification and simulated rate information.
- FR-005: Record inspection results and verified shipment information.
- FR-006: Identify differences between declared and verified shipment information.
- FR-007: Calculate potential revenue adjustments using simulated freight rates.
- FR-008: Track revenue adjustment review and approval status.
- FR-009: Generate terminal and inspector performance reports.
- FR-010: Generate shipment discrepancy and revenue recovery reports.
- FR-011: Maintain audit records for designated database changes.
- FR-012: Restrict database access according to assigned user roles.

## 6. Non-Functional Requirements

- NFR-001: Maintain data integrity through primary keys, foreign keys, and database constraints.
- NFR-002: Support a minimum of 10,000 synthetic shipment records.
- NFR-003: Improve frequently executed queries through appropriate indexing.
- NFR-004: Implement role-based database access controls.
- NFR-005: Protect sensitive configuration information from public repository exposure.
- NFR-006: Support transaction rollback and error handling.
- NFR-007: Maintain consistent database naming conventions.
- NFR-008: Provide reproducible installation and database initialization instructions.
- NFR-009: Validate system functionality through documented testing.

## 7. Business Rules

- BR-001: Every shipment must have a unique PRO number.
- BR-002: Every shipment must be associated with a valid customer.
- BR-003: Shipment origin and destination terminals must exist in the database.
- BR-004: Shipment weights and dimensions must contain valid positive values.
- BR-005: Every inspection must reference an existing shipment and authorized inspector.
- BR-006: Original shipment information must remain available for comparison with verified inspection results.
- BR-007: Revenue adjustments must reference documented inspection results.
- BR-008: Revenue adjustments must be reviewed before being marked as approved.
- BR-009: Designated database changes must be recorded for auditing purposes.
- BR-010: Freight classifications and rates must reference valid database records.

## 8. Project Scope

### In Scope

- PostgreSQL relational database development
- Synthetic freight data generation
- Shipment and inspection management
- Freight discrepancy identification
- Revenue recovery calculations
- Operational reporting
- Database views, functions, procedures, and triggers
- Role-based access controls
- Database performance optimization
- System testing and technical documentation

### Out of Scope

- Live carrier system integration
- Production customer or employee information
- Real customer billing transactions
- Full commercial transportation management system functionality
- Complete commercial freight rating and tariff calculations
- Production deployment

## 9. Assumptions and Constraints

- All project data will be synthetic.
- No proprietary employer or customer information will be used.
- Freight rates and revenue calculations will use simplified simulation models.
- The system will operate within a local PostgreSQL development environment.
- Enterprise integrations and dashboard development will be addressed in subsequent portfolio projects.

## 10. Acceptance Criteria

The project will be considered complete when:

- All defined database tables and relationships are implemented.
- At least 10,000 synthetic shipment records are successfully loaded.
- Shipment discrepancies are accurately identified.
- Simulated revenue adjustments produce validated results.
- Operational and management reports execute successfully.
- Database constraints and access controls pass documented tests.
- Query performance is evaluated and documented.
- Technical documentation and implementation instructions are completed.
- The project can be reproduced using the GitHub repository.