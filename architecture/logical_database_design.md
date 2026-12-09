# Logical Database Design

## Project Information

- Project: LTL Freight Management & Revenue Recovery System
- Author: Kaleb Dyess
- Date: December 9, 2026
- Version: 1.0
- Database: ltl_freight_db
- Status: Logical Design

## 1. Design Overview

The logical database design establishes the entities, attributes, relationships, and integrity requirements necessary to support LTL freight management, shipment inspections, and revenue recovery.

The database will use a relational model designed to minimize data redundancy, maintain accurate records, and support operational reporting.

## 2. Entity Definitions

| Entity | Primary Key | Business Purpose |
|---|---|---|
| customers | customer_id | Customer master data |
| terminals | terminal_id | Service center information |
| employees | employee_id | Employee and inspector information |
| shipments | shipment_id | Master shipment records |
| shipment_items | item_id | Individual freight item information |
| freight_classes | freight_class_id | Freight classification reference data |
| freight_rates | rate_id | Simulated freight pricing |
| inspections | inspection_id | Verified freight inspection results |
| revenue_adjustments | adjustment_id | Revenue recovery and billing corrections |
| audit_logs | audit_id | Database change history |

## 3. Logical Attributes

### customers

- customer_id (PK)
- customer_name
- contact_name
- email
- phone
- city
- state
- created_at

### terminals

- terminal_id (PK)
- terminal_code
- terminal_name
- city
- state
- created_at

### employees

- employee_id (PK)
- terminal_id (FK)
- first_name
- last_name
- job_title
- hire_date
- is_active

### shipments

- shipment_id (PK)
- pro_number
- customer_id (FK)
- origin_terminal_id (FK)
- destination_terminal_id (FK)
- shipment_date
- delivery_date
- shipment_status
- created_at

### shipment_items

- item_id (PK)
- shipment_id (FK)
- freight_class_id (FK)
- item_description
- declared_weight
- declared_length
- declared_width
- declared_height

### freight_classes

- freight_class_id (PK)
- class_code
- class_description

### freight_rates

- rate_id (PK)
- freight_class_id (FK)
- rate_per_cwt
- effective_date
- expiration_date

### inspections

- inspection_id (PK)
- item_id (FK)
- employee_id (FK)
- verified_freight_class_id (FK)
- inspection_date
- verified_weight
- verified_length
- verified_width
- verified_height
- inspection_notes

### revenue_adjustments

- adjustment_id (PK)
- inspection_id (FK)
- original_rate_id (FK)
- corrected_rate_id (FK)
- original_charge
- corrected_charge
- adjustment_status
- reviewed_by (FK)
- reviewed_at
- created_at

### audit_logs

- audit_id (PK)
- table_name
- record_id
- operation_type
- old_values
- new_values
- changed_by
- changed_at

## 4. Entity Relationships

| Parent Entity | Child Entity | Cardinality |
|---|---|---|
| customers | shipments | One-to-many |
| terminals | employees | One-to-many |
| terminals | shipments (origin) | One-to-many |
| terminals | shipments (destination) | One-to-many |
| shipments | shipment_items | One-to-many |
| freight_classes | shipment_items | One-to-many |
| freight_classes | freight_rates | One-to-many |
| shipment_items | inspections | One-to-many |
| employees | inspections | One-to-many |
| freight_classes | inspections | One-to-many |
| inspections | revenue_adjustments | One-to-many |
| freight_rates | revenue_adjustments (original rate) | One-to-many |
| freight_rates | revenue_adjustments (corrected rate) | One-to-many |
| employees | revenue_adjustments (reviewer) | One-to-many |

Each child record must reference a valid parent record where the relationship is mandatory.

Revenue adjustments may remain unreviewed until an authorized employee completes the review process.

Audit logs use logical record references to support auditing across multiple tables.

## 5. Database Normalization

### First Normal Form (1NF)

- Each column contains a single value.
- Each table contains uniquely identifiable records.
- Individual freight items are stored in separate rows.
- Repeating groups are eliminated from operational tables.

### Second Normal Form (2NF)

- Non-key attributes depend on the entire candidate key.
- Shipment-level information is separated from individual freight item information.
- Employee information is maintained independently from inspection records.

### Third Normal Form (3NF)

- Non-key attributes do not depend on other non-key attributes.
- Customer contact information is maintained within the customers table.
- Terminal information is maintained independently from shipment and employee records.
- Freight classifications and rates are maintained in dedicated reference tables.

The operational database will target Third Normal Form. Historical billing snapshots and audit records are intentional exceptions where preserving historical information is necessary.

## 6. Data Integrity Requirements

- Every table must have a primary key.
- Foreign keys must reference valid parent records.
- PRO numbers must be unique.
- Terminal codes must be unique.
- Freight class codes must be unique.
- Declared and verified weights must be positive.
- Freight dimensions must be positive.
- Freight rates must be positive.
- Rate effective dates must precede expiration dates when an expiration date exists.
- Shipment delivery dates cannot precede shipment dates.
- Inspection dates cannot precede the associated shipment date.
- Approved adjustments must include reviewer information.
- Historical operational records must be protected against unintended deletion.

Cross-table business rules will be enforced through appropriate database logic and validation.

## 7. Revenue Recovery Design

Revenue recovery calculations will compare declared shipment item information against verified inspection information.

The simplified freight rating model will calculate charges using weight in hundredweight (CWT) and the applicable simulated freight rate.

Original Charge = (Declared Weight / 100) x Original Rate

Corrected Charge = (Verified Weight / 100) x Corrected Rate

Revenue Adjustment = Corrected Charge - Original Charge

Positive adjustments represent potential additional revenue. Negative adjustments represent potential billing credits.

Calculated charges will be rounded to two decimal places. Historical charge values will be preserved for auditing purposes.

Repeated inspections must not result in duplicate billing recovery. Adjustment approval and supersession rules will be defined during implementation.

This model is intended for simulation and does not represent a complete commercial LTL pricing engine.

## 8. Design Decisions

- Use surrogate primary keys for operational entities.
- Maintain PRO numbers as unique business identifiers.
- Separate shipment headers from individual freight items.
- Record inspections at the freight item level.
- Preserve declared information independently from verified inspection information.
- Maintain historical freight rates using effective dates.
- Calculate revenue adjustments from stored original and corrected charges.
- Preserve audit history independently from operational records.
- Use restrictive deletion rules for historical operational data.

## 9. Next Phase

The logical database design will serve as the foundation for the detailed entity relationship diagram and physical PostgreSQL schema.

Column data types, nullability, default values, constraints, indexing strategies, and database programming requirements will be finalized during physical implementation.