# LTL Freight Management & Revenue Recovery System

An end-to-end PostgreSQL database solution designed
to simulate less-than-truckload (LTL) freight
management, shipment auditing, revenue recovery,
billing workflows, and operational analytics.

**Developed by Kaleb Dyess**  
Supply Chain Systems Portfolio | Project 01  
December 2026

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-4169E1)
![Python](https://img.shields.io/badge/Python-3-3776AB)
![SQL](https://img.shields.io/badge/SQL-PL%2FpgSQL-blue)
![Validation](https://img.shields.io/badge/Validation-20%2F20-success)
![Status](https://img.shields.io/badge/Status-Completed-success)

## Project Overview

Freight transportation organizations rely on accurate
shipment weights, dimensions, classifications, and
pricing to maintain billing accuracy and protect
revenue.

This project simulates a centralized freight management
system that identifies discrepancies between declared
and verified shipment characteristics, calculates
potential billing adjustments, and supports controlled
billing approval workflows.

The project draws on my professional experience in
freight weight and research (W&R) operations and
combines transportation business knowledge with
database engineering and analytics.

All data and pricing are synthetic.

## Key Results

| Metric | Result |
|---|---:|
| Relational database tables | 12 |
| Database columns | 95 |
| Shipments | 10,000 |
| Shipment items | 15,000 |
| Freight inspections | 3,000 |
| Linear measurements | 12,000 |
| Potential billing adjustments | 2,212 |
| Net simulated billing adjustments | $337,944.30 |
| Reporting views | 6 |
| Reusable business functions | 5 |
| Billing stored procedures | 2 |
| Audit triggers | 4 |
| Database security roles | 4 |
| Consolidated validation checks | 20/20 |

## Business Objectives

- Centralize freight and shipment information.
- Identify weight and classification discrepancies.
- Automate potential revenue adjustment calculations.
- Evaluate extreme length and linear footage charges.
- Prevent duplicate billing adjustments.
- Enforce controlled billing approval workflows.
- Improve operational visibility through SQL reporting.
- Maintain data integrity and auditability.
- Optimize database query performance.

## Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL 18 | Relational database management |
| SQL | Data processing and operational analytics |
| PL/pgSQL | Functions, procedures, and triggers |
| Python | Synthetic data generation and ingestion |
| Psycopg | PostgreSQL connectivity |
| Faker | Synthetic data generation |
| pgAdmin 4 | Database administration |
| Visual Studio Code | Development environment |
| Git and GitHub | Version control |
| Draw.io | Preliminary database modeling |

## System Architecture

```mermaid
flowchart TD
    A[Python Synthetic Data Generation] --> B[PostgreSQL Database]
    B --> C[Freight Inspection and Validation]
    C --> D[Business Rule Processing]
    D --> E[Revenue Adjustment Engine]
    E --> F[Billing Review and Approval]
    F --> G[Operational Analytics and Reporting]
    B --> H[Role-Based Access Control]
    C --> I[Audit Logging]
    E --> I
    F --> I
```

## Database Design

The system implements 12 relational tables covering
customers, terminals, employees, shipments, freight
items, classifications, pricing, inspections,
measurements, revenue adjustments, and audit logs.

The database incorporates primary keys, foreign keys,
check constraints, unique constraints, generated
columns, and targeted indexes.

![Database Schema](architecture/database_schema.png)

The editable pgAdmin ERD contains the complete
relationship diagram.

- [Database ERD](architecture/database_erd.pgerd)
- [Logical Database Design](architecture/logical_database_design.md)
- [Data Dictionary](documentation/data_dictionary.csv)

## Freight Business Rules

### Weight and Classification

Compare declared shipment information against verified
inspection results to identify billing discrepancies.

### Extreme Length

Evaluate freight measuring 84 inches or greater for
applicable extreme length charges.

### Linear Footage

Evaluate shipments with at least 15 billable linear feet.

Weight-based linear footage:

    Total shipment weight / 1,000

Billable linear footage:

    MAX(Physical linear feet, Weight-based linear feet)

### Revenue Adjustment

    Corrected charge - Original charge

Pricing calculations use simplified simulated rates.

## Revenue Recovery Analysis

| Adjustment Type | Count | Net Adjustment |
|---|---:|---:|
| Reweigh | 865 | $192,400.54 |
| Weight and Class | 338 | $77,288.73 |
| Linear Footage | 375 | $64,409.28 |
| Extreme Length | 160 | $20,000.00 |
| Reclassification | 474 | -$16,154.25 |
| **Total** | **2,212** | **$337,944.30** |

Reweigh adjustments represented 56.93% of net
potential revenue.

Combined weight and classification adjustments
produced the highest average adjustment value
at $228.66.

Negative reclassification adjustments demonstrate
that the system supports billing accuracy rather
than exclusively maximizing carrier revenue.

![Revenue Recovery Analysis](screenshots/40_revenue_recovery_business_analysis.png)

## Billing Workflow

```mermaid
flowchart LR
    A[Pending] --> B[Approved]
    A --> C[Rejected]
    B --> D[Applied]
```

Stored procedures support adjustment review and
application.

Partial unique indexes prevent duplicate adjustments
against the same applicable source record.

Pending adjustments cannot be applied before approval.

## Database Security

Four role-based access control groups support
separation of operational responsibilities.

| Role | Responsibility |
|---|---|
| W&R Inspector | Freight inspection and measurement |
| Billing Analyst | Billing review and application |
| Operations Manager | Operational oversight and audit review |
| Reporting Analyst | Authorized read-only reporting |

Database permissions were tested against defined
authorized and unauthorized access scenarios.

## Audit Logging

Four audit triggers capture INSERT, UPDATE, and DELETE
operations across critical operational tables.

Audit records include:

- Table and record identifiers
- Operation type
- Previous and updated JSONB values
- Database user
- Timestamp

![Audit Lifecycle Validation](screenshots/37_audit_lifecycle_validation.png)

## Performance Optimization

Targeted B-tree indexes improved the tested
operational lookup queries.

| Query | Before | After | Reduction |
|---|---:|---:|---:|
| Shipment lookup | 1.020 ms | 0.117 ms | 88.5% |
| Inspection lookup | 0.619 ms | 0.058 ms | 90.6% |

PostgreSQL execution plans confirmed index-based
access following optimization.

These are individual synthetic workload benchmarks.
The inspection query returned zero matching records.
Results are not universal performance guarantees.

![Indexed Shipment Query](screenshots/34_shipment_post_index_performance.png)

## Testing and Validation

Validation covered:

- Database schema and constraints
- Referential integrity
- Freight business calculations
- Generated columns
- Revenue adjustment calculations
- Role-based permissions
- Audit lifecycle operations
- Duplicate adjustment prevention
- Billing approval safeguards
- Transaction rollback
- Query performance

The consolidated system validation returned
20 out of 20 passing checks.

![Final System Validation](screenshots/36_final_system_validation.png)
## Installation and Setup

### Prerequisites

- PostgreSQL 18
- Python 3
- pgAdmin 4
- Git

### 1. Clone the Repository

    git clone https://github.com/kalebcyber/ltl-freight-management-system.git
    cd ltl-freight-management-system

### 2. Install Python Dependencies

    python -m pip install -r requirements.txt

### 3. Configure Environment Variables

Copy .env.example to .env and configure your local
PostgreSQL connection credentials.

### 4. Create the Database

Execute the following in PostgreSQL:

    CREATE DATABASE ltl_freight_db;

Connect to ltl_freight_db using pgAdmin.

### 5. Initialize the Schema

Execute:

    sql/01_create_schema.sql

### 6. Generate Synthetic Data

From the project root, execute:

    python scripts/generate_data.py

### 7. Implement Database Components

Execute the remaining SQL scripts in numerical order,
reviewing any embedded validation sections.

    02_operational_analytics.sql
    03_revenue_recovery.sql
    04_database_views.sql
    05_database_functions.sql
    06_stored_procedures.sql
    07_audit_triggers.sql
    08_database_security.sql
    09_performance_optimization.sql

Database administration privileges are required
for role creation and permission configuration.

### 8. Validate the System

The tests directory contains schema, security,
consolidated system, and behavioral validation scripts.

Run schema validation before synthetic data ingestion.
Run the remaining validation scripts after implementation.

Use a dedicated development database. Exact financial
results may vary if synthetic data generation changes.

The complete installation sequence has not been
independently retested on a fresh environment.
## Repository Structure

    ltl-freight-management-system/
    ├── architecture/
    ├── data/
    ├── documentation/
    ├── scripts/
    ├── screenshots/
    ├── sql/
    ├── tests/
    ├── .gitignore
    ├── requirements.txt
    └── README.md

## Documentation

- [Business Requirements](documentation/business_requirements.md)
- [Technical Documentation](documentation/technical_documentation.md)
- [Logical Database Design](architecture/logical_database_design.md)
- [Data Dictionary](documentation/data_dictionary.csv)
- [Business Findings](documentation/business_findings.md)
- [Performance Optimization](documentation/performance_optimization.md)

## Skills Demonstrated

- Relational database design
- Advanced SQL programming
- Python data generation and ingestion
- Transportation systems analysis
- Freight auditing and reconciliation
- Revenue recovery analytics
- Business rule automation
- Database administration
- Role-based access control
- Audit logging
- Query performance optimization
- Software testing and validation
- Technical and business documentation
- Git version control

## Data Privacy and Limitations

All operational data and pricing are synthetic.

No confidential employer information, proprietary
carrier records, or actual customer data is used.

The financial results represent potential net billing
adjustments rather than actual recovered revenue.

The system is a portfolio simulation, not a complete
commercial freight billing platform. Production use
would require additional pricing, security,
concurrency, and integration validation.

## Future Development

This database establishes the foundation for an
interconnected supply chain systems portfolio covering:

- Power BI revenue recovery dashboards
- Freight auditing automation
- Transportation management systems
- EDI trading partner integration
- ERP implementation
- Warehouse management systems
- Enterprise API integration
- Application support and UAT
- Transportation network optimization

## Author

**Kaleb Dyess**

Information Science & Technology  
University of Wisconsin-Milwaukee

Professional background in LTL freight operations,
weight and research, shipment auditing, and
data reconciliation.

**GitHub:** [kalebcyber](https://github.com/kalebcyber)
