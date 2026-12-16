-- ==================================================
-- Project 01: LTL Freight Management System
-- Author: Kaleb Dyess
-- File: 01_create_schema.sql
-- Purpose: Create the relational database schema
-- ==================================================

BEGIN;

-- 1. Customers
CREATE TABLE customers (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_name VARCHAR(150) NOT NULL,
    contact_name VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(25),
    city VARCHAR(100) NOT NULL,
    state CHAR(2) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Terminals
CREATE TABLE terminals (
    terminal_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    terminal_code VARCHAR(10) NOT NULL UNIQUE,
    terminal_name VARCHAR(150) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state CHAR(2) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Freight Classes
CREATE TABLE freight_classes (
    freight_class_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    class_code NUMERIC(5,1) NOT NULL UNIQUE,
    class_description VARCHAR(255),
    CONSTRAINT chk_class_code
        CHECK (class_code BETWEEN 50 AND 500)
);

-- 4. Employees
CREATE TABLE employees (
    employee_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    terminal_id INTEGER NOT NULL REFERENCES terminals(terminal_id),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    job_title VARCHAR(100) NOT NULL,
    hire_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 5. Shipments
CREATE TABLE shipments (
    shipment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pro_number VARCHAR(20) NOT NULL UNIQUE,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    origin_terminal_id INTEGER NOT NULL REFERENCES terminals(terminal_id),
    destination_terminal_id INTEGER NOT NULL REFERENCES terminals(terminal_id),
    shipment_date DATE NOT NULL,
    delivery_date DATE,
    shipment_status VARCHAR(30) NOT NULL DEFAULT 'Pending',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_shipment_status
        CHECK (shipment_status IN (
            'Pending',
            'In Transit',
            'Delivered',
            'Exception',
            'Cancelled'
        )),

    CONSTRAINT chk_delivery_date
        CHECK (delivery_date >= shipment_date)
);

-- 6. Freight Rates
CREATE TABLE freight_rates (
    rate_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    freight_class_id INTEGER NOT NULL REFERENCES freight_classes(freight_class_id),
    rate_per_cwt NUMERIC(10,2) NOT NULL,
    effective_date DATE NOT NULL,
    expiration_date DATE,

    CONSTRAINT chk_positive_rate
        CHECK (rate_per_cwt > 0),

    CONSTRAINT chk_rate_dates
        CHECK (expiration_date > effective_date),

    CONSTRAINT uq_freight_rate
        UNIQUE (freight_class_id, effective_date)
);

-- 7. Shipment Items
CREATE TABLE shipment_items (
    item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipment_id INTEGER NOT NULL REFERENCES shipments(shipment_id),
    freight_class_id INTEGER NOT NULL REFERENCES freight_classes(freight_class_id),
    item_description VARCHAR(255) NOT NULL,
    declared_pallet_count INTEGER NOT NULL,
    declared_weight NUMERIC(12,2) NOT NULL,
    declared_length NUMERIC(10,2) NOT NULL,
    declared_width NUMERIC(10,2) NOT NULL,
    declared_height NUMERIC(10,2) NOT NULL,

    CONSTRAINT chk_declared_pallet_count
        CHECK (declared_pallet_count >= 0),

    CONSTRAINT chk_declared_weight
        CHECK (declared_weight > 0),

    CONSTRAINT chk_declared_dimensions
        CHECK (
            declared_length > 0
            AND declared_width > 0
            AND declared_height > 0
        )
);

-- 8. Inspections
CREATE TABLE inspections (
    inspection_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    item_id INTEGER NOT NULL REFERENCES shipment_items(item_id),
    employee_id INTEGER NOT NULL REFERENCES employees(employee_id),
    verified_freight_class_id INTEGER NOT NULL REFERENCES freight_classes(freight_class_id),
    inspection_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    verified_pallet_count INTEGER NOT NULL,
    verified_weight NUMERIC(12,2) NOT NULL,
    verified_length NUMERIC(10,2) NOT NULL,
    verified_width NUMERIC(10,2) NOT NULL,
    verified_height NUMERIC(10,2) NOT NULL,
    inspection_notes TEXT,

    CONSTRAINT chk_verified_pallet_count
        CHECK (verified_pallet_count >= 0),

    CONSTRAINT chk_verified_weight
        CHECK (verified_weight > 0),

    CONSTRAINT chk_verified_dimensions
        CHECK (
            verified_length > 0
            AND verified_width > 0
            AND verified_height > 0
        )
);

-- 9. Shipment Linear Measurements
CREATE TABLE shipment_linear_measurements (
    measurement_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipment_id INTEGER NOT NULL REFERENCES shipments(shipment_id),
    employee_id INTEGER REFERENCES employees(employee_id),
    measurement_type VARCHAR(10) NOT NULL,
    physical_linear_feet NUMERIC(8,2) NOT NULL,
    total_shipment_weight NUMERIC(12,2) NOT NULL,

    weight_based_linear_feet NUMERIC(12,3)
        GENERATED ALWAYS AS (
            total_shipment_weight / 1000.0
        ) STORED,

    billable_linear_feet NUMERIC(12,3)
        GENERATED ALWAYS AS (
            GREATEST(
                physical_linear_feet,
                total_shipment_weight / 1000.0
            )
        ) STORED,

    measured_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_measurement_type
        CHECK (measurement_type IN ('Declared', 'Verified')),

    CONSTRAINT chk_physical_linear_feet
        CHECK (physical_linear_feet >= 0),

    CONSTRAINT chk_total_shipment_weight
        CHECK (total_shipment_weight > 0),

    CONSTRAINT chk_measurement_employee
        CHECK (
            measurement_type <> 'Verified'
            OR employee_id IS NOT NULL
        )
);

-- 10. Accessorial Rates
CREATE TABLE accessorial_rates (
    accessorial_rate_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    accessorial_type VARCHAR(30) NOT NULL,
    charge_method VARCHAR(30) NOT NULL,
    charge_rate NUMERIC(12,2) NOT NULL,
    effective_date DATE NOT NULL,
    expiration_date DATE,

    CONSTRAINT chk_accessorial_type
        CHECK (accessorial_type IN (
            'Extreme Length',
            'Linear Footage'
        )),

    CONSTRAINT chk_charge_method
        CHECK (charge_method IN (
            'Flat Rate',
            'Per Linear Foot'
        )),

    CONSTRAINT chk_accessorial_rate
        CHECK (charge_rate >= 0),

    CONSTRAINT chk_accessorial_dates
        CHECK (expiration_date > effective_date),

    CONSTRAINT uq_accessorial_rate
        UNIQUE (accessorial_type, effective_date)
);

-- 11. Revenue Adjustments
CREATE TABLE revenue_adjustments (
    adjustment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inspection_id INTEGER REFERENCES inspections(inspection_id),
    measurement_id INTEGER REFERENCES shipment_linear_measurements(measurement_id),
    original_rate_id INTEGER REFERENCES freight_rates(rate_id),
    corrected_rate_id INTEGER REFERENCES freight_rates(rate_id),
    accessorial_rate_id INTEGER REFERENCES accessorial_rates(accessorial_rate_id),
    adjustment_type VARCHAR(30) NOT NULL,
    original_charge NUMERIC(12,2) NOT NULL,
    corrected_charge NUMERIC(12,2) NOT NULL,

    adjustment_amount NUMERIC(12,2)
        GENERATED ALWAYS AS (
            corrected_charge - original_charge
        ) STORED,

    adjustment_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    reviewed_by INTEGER REFERENCES employees(employee_id),
    reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_adjustment_type
        CHECK (adjustment_type IN (
            'Reweigh',
            'Reclassification',
            'Weight and Class',
            'Extreme Length',
            'Linear Footage'
        )),

    CONSTRAINT chk_adjustment_charges
        CHECK (
            original_charge >= 0
            AND corrected_charge >= 0
        ),

    CONSTRAINT chk_adjustment_source
        CHECK (
            (
                adjustment_type IN (
                    'Reweigh',
                    'Reclassification',
                    'Weight and Class'
                )
                AND inspection_id IS NOT NULL
                AND measurement_id IS NULL
                AND original_rate_id IS NOT NULL
                AND corrected_rate_id IS NOT NULL
                AND accessorial_rate_id IS NULL
            )
            OR
            (
                adjustment_type = 'Extreme Length'
                AND inspection_id IS NOT NULL
                AND measurement_id IS NULL
                AND accessorial_rate_id IS NOT NULL
                AND original_rate_id IS NULL
                AND corrected_rate_id IS NULL
            )
            OR
            (
                adjustment_type = 'Linear Footage'
                AND measurement_id IS NOT NULL
                AND inspection_id IS NULL
                AND accessorial_rate_id IS NOT NULL
                AND original_rate_id IS NULL
                AND corrected_rate_id IS NULL
            )
        ),

    CONSTRAINT chk_adjustment_status
        CHECK (adjustment_status IN (
            'Pending',
            'Approved',
            'Rejected',
            'Applied'
        )),

    CONSTRAINT chk_adjustment_review
        CHECK (
            (
                adjustment_status = 'Pending'
                AND reviewed_by IS NULL
                AND reviewed_at IS NULL
            )
            OR
            (
                adjustment_status IN (
                    'Approved',
                    'Rejected',
                    'Applied'
                )
                AND reviewed_by IS NOT NULL
                AND reviewed_at IS NOT NULL
            )
        )
);

-- 12. Audit Logs
CREATE TABLE audit_logs (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name VARCHAR(100) NOT NULL,
    record_id BIGINT NOT NULL,
    operation_type VARCHAR(10) NOT NULL,
    old_values JSONB,
    new_values JSONB,
    changed_by VARCHAR(150) NOT NULL DEFAULT CURRENT_USER,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_operation_type
        CHECK (operation_type IN (
            'INSERT',
            'UPDATE',
            'DELETE'
        ))
);

COMMIT;