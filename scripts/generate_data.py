# ==================================================
# Project 01: LTL Freight Management System
# Author: Kaleb Dyess
# Purpose: Generate and import synthetic freight data
# ==================================================

import os
import random
import time
from pathlib import Path
from datetime import date, datetime, timedelta, timezone

import psycopg
from faker import Faker
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parents[1]
load_dotenv(ROOT / ".env")

random.seed(42)
Faker.seed(42)
fake = Faker("en_US")

TODAY = date.today()
START_DATE = TODAY - timedelta(days=365)
RATE_DATE = START_DATE - timedelta(days=30)

TARGET_COUNTS = {
    "customers": 500,
    "terminals": 25,
    "employees": 100,
    "freight_classes": 18,
    "freight_rates": 18,
    "accessorial_rates": 2,
    "shipments": 10000,
    "shipment_items": 15000,
    "inspections": 3000,
    "shipment_linear_measurements": 12000,
    "revenue_adjustments": 0,
    "audit_logs": 0
}

LOCATIONS = [
    ("Racine", "WI"),
    ("Milwaukee", "WI"),
    ("Madison", "WI"),
    ("Green Bay", "WI"),
    ("Kenosha", "WI"),
    ("Chicago", "IL"),
    ("Joliet", "IL"),
    ("Rockford", "IL"),
    ("Peoria", "IL"),
    ("Springfield", "IL"),
    ("Indianapolis", "IN"),
    ("Fort Wayne", "IN"),
    ("South Bend", "IN"),
    ("Detroit", "MI"),
    ("Grand Rapids", "MI"),
    ("Lansing", "MI"),
    ("Columbus", "OH"),
    ("Cleveland", "OH"),
    ("Cincinnati", "OH"),
    ("Dayton", "OH"),
    ("Minneapolis", "MN"),
    ("St. Paul", "MN"),
    ("Des Moines", "IA"),
    ("St. Louis", "MO"),
    ("Kansas City", "MO")
]

FREIGHT_CLASSES = [
    50, 55, 60, 65, 70, 77.5, 85, 92.5,
    100, 110, 125, 150, 175, 200,
    250, 300, 400, 500
]

COMMODITIES = [
    "Automotive Parts",
    "Industrial Equipment",
    "Building Materials",
    "Furniture",
    "Electrical Components",
    "Packaging Materials",
    "Machinery Parts",
    "Commercial Appliances",
    "Metal Products",
    "Plastic Products",
    "Retail Merchandise",
    "Hardware Supplies"
]


def connect_db():
    return psycopg.connect(
        host=os.getenv("DB_HOST"),
        port=os.getenv("DB_PORT"),
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD")
    )


def insert_rows(cur, table, columns, rows, id_column=None):
    """Bulk insert records and optionally return generated IDs."""

    placeholders = ", ".join(["%s"] * len(columns))
    column_names = ", ".join(columns)

    query = (
        f"INSERT INTO {table} ({column_names}) "
        f"VALUES ({placeholders})"
    )

    if id_column:
        query += f" RETURNING {id_column}"
        cur.executemany(query, rows, returning=True)

        ids = []

        while True:
            ids.append(cur.fetchone()[0])

            if not cur.nextset():
                break

        print(f"[SUCCESS] {table}: {len(ids):,} records")
        return ids

    cur.executemany(query, rows)
    print(f"[SUCCESS] {table}: {len(rows):,} records")


def verify_empty_database(cur):
    """Prevent accidental duplicate imports."""

    for table in TARGET_COUNTS:
        cur.execute(f"SELECT COUNT(*) FROM {table}")
        count = cur.fetchone()[0]

        if count != 0:
            raise RuntimeError(
                f"{table} already contains {count} records. "
                "Import cancelled to prevent duplicates."
            )


def generate_customers(cur):
    rows = []

    for i in range(500):
        city, state = random.choice(LOCATIONS)

        rows.append((
            fake.company() + f" - {i + 1}",
            fake.name(),
            f"customer{i + 1}@example.com",
            f"262-555-{100 + i:04d}",
            city,
            state
        ))

    return insert_rows(
        cur,
        "customers",
        [
            "customer_name", "contact_name",
            "email", "phone", "city", "state"
        ],
        rows,
        "customer_id"
    )


def generate_terminals(cur):
    rows = []

    for i, (city, state) in enumerate(LOCATIONS, 1):
        rows.append((
            f"T{i:03d}",
            f"{city} Freight Terminal",
            city,
            state
        ))

    return insert_rows(
        cur,
        "terminals",
        ["terminal_code", "terminal_name", "city", "state"],
        rows,
        "terminal_id"
    )


def generate_employees(cur, terminal_ids):
    rows = []

    job_titles = [
        "W&R Inspector",
        "W&R Inspector",
        "Operations Supervisor",
        "Billing Analyst"
    ]

    for terminal_id in terminal_ids:
        for job_title in job_titles:
            rows.append((
                terminal_id,
                fake.first_name(),
                fake.last_name(),
                job_title,
                TODAY - timedelta(
                    days=random.randint(400, 3650)
                ),
                True
            ))

    employee_ids = insert_rows(
        cur,
        "employees",
        [
            "terminal_id", "first_name", "last_name",
            "job_title", "hire_date", "is_active"
        ],
        rows,
        "employee_id"
    )

    inspectors = {}

    for employee_id, row in zip(employee_ids, rows):
        terminal_id = row[0]

        if row[3] == "W&R Inspector":
            inspectors.setdefault(
                terminal_id, []
            ).append(employee_id)

    return inspectors


def generate_pricing(cur):
    class_rows = [
        (code, f"NMFC Freight Class {code}")
        for code in FREIGHT_CLASSES
    ]

    class_ids = insert_rows(
        cur,
        "freight_classes",
        ["class_code", "class_description"],
        class_rows,
        "freight_class_id"
    )

    # Simplified fictional pricing per hundredweight.
    rate_rows = [
        (
            class_id,
            round(8 + code * 0.12, 2),
            RATE_DATE,
            None
        )
        for class_id, code in zip(
            class_ids, FREIGHT_CLASSES
        )
    ]

    insert_rows(
        cur,
        "freight_rates",
        [
            "freight_class_id", "rate_per_cwt",
            "effective_date", "expiration_date"
        ],
        rate_rows
    )

    # Fictional accessorial rates, not carrier tariffs.
    accessorial_rows = [
        (
            "Extreme Length", "Flat Rate",
            125.00, RATE_DATE, None
        ),
        (
            "Linear Footage", "Per Linear Foot",
            25.00, RATE_DATE, None
        )
    ]

    insert_rows(
        cur,
        "accessorial_rates",
        [
            "accessorial_type", "charge_method",
            "charge_rate", "effective_date",
            "expiration_date"
        ],
        accessorial_rows
    )

    return class_ids


def generate_shipments(cur, customer_ids, terminal_ids):
    rows = []

    statuses = [
        "Delivered",
        "In Transit",
        "Pending",
        "Exception",
        "Cancelled"
    ]

    for i in range(10000):
        origin, destination = random.sample(
            terminal_ids, 2
        )

        status = random.choices(
            statuses,
            weights=[85, 7, 3, 4, 1],
            k=1
        )[0]

        if status == "Delivered":
            shipment_date = START_DATE + timedelta(
                days=random.randint(0, 350)
            )

            delivery_date = shipment_date + timedelta(
                days=random.randint(1, 7)
            )

        else:
            shipment_date = TODAY - timedelta(
                days=random.randint(0, 10)
            )
            delivery_date = None

        rows.append((
            f"{1000000000 + i}",
            random.choice(customer_ids),
            origin,
            destination,
            shipment_date,
            delivery_date,
            status
        ))

    shipment_ids = insert_rows(
        cur,
        "shipments",
        [
            "pro_number", "customer_id",
            "origin_terminal_id",
            "destination_terminal_id",
            "shipment_date", "delivery_date",
            "shipment_status"
        ],
        rows,
        "shipment_id"
    )

    return dict(zip(shipment_ids, rows))


def generate_items(cur, shipments, class_ids):
    rows = []

    shipment_ids = list(shipments)

    # Every shipment receives at least one item.
    # Exactly 5,000 shipments receive a second item.
    extra_items = set(
        random.sample(shipment_ids, 5000)
    )

    for shipment_id in shipment_ids:
        item_count = 2 if shipment_id in extra_items else 1

        for _ in range(item_count):
            pallets = random.randint(1, 8)
            weight = round(
                pallets * random.uniform(150, 1800), 2
            )

            length = random.choices(
                [40, 48, 60, 72, 84, 96, 120],
                weights=[10, 50, 15, 10, 5, 5, 5],
                k=1
            )[0]

            rows.append((
                shipment_id,
                random.choice(class_ids),
                random.choice(COMMODITIES),
                pallets,
                weight,
                length,
                random.choice([36, 40, 42, 48]),
                random.randint(24, 72)
            ))

    item_ids = insert_rows(
        cur,
        "shipment_items",
        [
            "shipment_id", "freight_class_id",
            "item_description", "declared_pallet_count",
            "declared_weight", "declared_length",
            "declared_width", "declared_height"
        ],
        rows,
        "item_id"
    )

    return dict(zip(item_ids, rows))


def generate_inspections(
    cur, items, shipments, inspectors, class_ids
):
    rows = []
    verified_weights = {}

    eligible_items = [
        item_id
        for item_id, item in items.items()
        if shipments[item[0]][6] == "Delivered"
    ]

    selected_items = random.sample(
        eligible_items, 3000
    )

    for item_id in selected_items:
        item = items[item_id]
        shipment = shipments[item[0]]

        employee_id = random.choice(
            inspectors[shipment[2]]
        )

        verified_class = item[1]
        verified_pallets = item[3]
        verified_weight = item[4]
        verified_length = item[5]
        verified_width = item[6]
        verified_height = item[7]

        notes = []

        # Simulate freight weight discrepancies.
        if random.random() < 0.40:
            verified_weight = round(
                item[4] * random.uniform(1.05, 1.35),
                2
            )
            notes.append("Weight discrepancy")

        # Simulate classification discrepancies.
        if random.random() < 0.25:
            alternatives = [
                c for c in class_ids if c != item[1]
            ]

            verified_class = random.choice(alternatives)
            notes.append("Classification discrepancy")

        # Simulate dimension discrepancies.
        if random.random() < 0.15:
            verified_length += random.choice(
                [12, 24, 36]
            )
            notes.append("Length discrepancy")

        if verified_length >= 84:
            notes.append("Extreme length freight")

        inspection_date = datetime.combine(
            shipment[4],
            datetime.min.time(),
            tzinfo=timezone.utc
        ) + timedelta(hours=12)

        rows.append((
            item_id,
            employee_id,
            verified_class,
            inspection_date,
            verified_pallets,
            verified_weight,
            verified_length,
            verified_width,
            verified_height,
            "; ".join(notes) if notes
            else "No discrepancies identified"
        ))

        verified_weights[item_id] = verified_weight

    insert_rows(
        cur,
        "inspections",
        [
            "item_id", "employee_id",
            "verified_freight_class_id",
            "inspection_date", "verified_pallet_count",
            "verified_weight", "verified_length",
            "verified_width", "verified_height",
            "inspection_notes"
        ],
        rows
    )

    return verified_weights


def generate_linear_measurements(
    cur, shipments, items, inspectors, verified_weights
):
    rows = []
    shipment_weights = {}
    shipment_pallets = {}
    corrected_weights = {}

    for item_id, item in items.items():
        shipment_id = item[0]

        shipment_weights[shipment_id] = (
            shipment_weights.get(shipment_id, 0)
            + item[4]
        )

        shipment_pallets[shipment_id] = (
            shipment_pallets.get(shipment_id, 0)
            + item[3]
        )

        corrected_weights[shipment_id] = (
            corrected_weights.get(shipment_id, 0)
            + verified_weights.get(item_id, item[4])
        )

    eligible_shipments = [
        shipment_id
        for shipment_id, shipment in shipments.items()
        if shipment[6] == "Delivered"
    ]

    verified_shipments = set(
        random.sample(eligible_shipments, 2000)
    )

    for shipment_id, shipment in shipments.items():

        # Simulated physical measurements.
        # Not a trailer loading optimization calculation.
        physical_lf = round(
            shipment_pallets[shipment_id]
            * random.uniform(1.8, 2.5),
            2
        )

        declared_weight = round(
            shipment_weights[shipment_id], 2
        )

        measurement_date = datetime.combine(
            shipment[4],
            datetime.min.time(),
            tzinfo=timezone.utc
        ) + timedelta(hours=8)

        rows.append((
            shipment_id,
            None,
            "Declared",
            physical_lf,
            declared_weight,
            measurement_date
        ))

        if shipment_id in verified_shipments:

            verified_lf = physical_lf

            if random.random() < 0.30:
                verified_lf = round(
                    physical_lf + random.uniform(1, 6),
                    2
                )

            employee_id = random.choice(
                inspectors[shipment[2]]
            )

            rows.append((
                shipment_id,
                employee_id,
                "Verified",
                verified_lf,
                round(corrected_weights[shipment_id], 2),
                measurement_date + timedelta(hours=6)
            ))

    insert_rows(
        cur,
        "shipment_linear_measurements",
        [
            "shipment_id", "employee_id",
            "measurement_type", "physical_linear_feet",
            "total_shipment_weight", "measured_at"
        ],
        rows
    )


def validate_import(cur):
    print("\n" + "=" * 55)
    print("DATA IMPORT VALIDATION")
    print("=" * 55)

    total_records = 0

    for table, expected in TARGET_COUNTS.items():
        cur.execute(f"SELECT COUNT(*) FROM {table}")
        actual = cur.fetchone()[0]

        if actual != expected:
            raise RuntimeError(
                f"{table}: expected {expected}, got {actual}"
            )

        print(f"[PASS] {table:<32} {actual:>7,}")
        total_records += actual

    print("-" * 55)
    print(f"Total records: {total_records:,}")


def main():
    start_time = time.perf_counter()

    print("=" * 55)
    print("LTL FREIGHT MANAGEMENT SYSTEM")
    print("Synthetic Data Generation and Ingestion")
    print("=" * 55)

    try:
        with connect_db() as conn:
            with conn.cursor() as cur:

                print("\nDatabase connection successful.")
                verify_empty_database(cur)

                customer_ids = generate_customers(cur)
                terminal_ids = generate_terminals(cur)

                inspectors = generate_employees(
                    cur, terminal_ids
                )

                class_ids = generate_pricing(cur)

                shipments = generate_shipments(
                    cur, customer_ids, terminal_ids
                )

                items = generate_items(
                    cur, shipments, class_ids
                )

                verified_weights = generate_inspections(
                    cur, items, shipments,
                    inspectors, class_ids
                )

                generate_linear_measurements(
                    cur, shipments, items,
                    inspectors, verified_weights
                )

                validate_import(cur)

        elapsed = time.perf_counter() - start_time

        print("\nALL DATA SUCCESSFULLY IMPORTED")
        print(f"Execution time: {elapsed:.2f} seconds")
        print("Transaction committed successfully.")

    except Exception as error:
        print(f"\n[ERROR] {error}")
        print("Import failed. Transaction rolled back.")
        raise SystemExit(1)


if __name__ == "__main__":
    main()
