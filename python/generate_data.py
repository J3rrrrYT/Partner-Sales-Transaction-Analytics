import csv
import random
from datetime import date, timedelta
from pathlib import Path

# Reproducible synthetic dataset
random.seed(42)

DATA_DIR = Path(__file__).resolve().parent.parent / "data"
DATA_DIR.mkdir(exist_ok=True)

NUM_PARTNERS = 100
NUM_TRANSACTIONS = 10000

regions = ["APAC", "EMEA", "AMER"]

partner_types = [
    "Reseller",
    "Distributor",
    "Service Provider"
]

prefixes = [
    "Nexora", "CloudBridge", "Vertex", "Quantum",
    "BluePeak", "Nova", "Apex", "Orbit",
    "Zenith", "CoreLink"
]

suffixes = [
    "Technologies", "Solutions", "Systems",
    "Digital", "Networks", "Global",
    "Consulting", "Enterprises",
    "Services", "Innovations"
]

categories = [
    "Cloud", "Software", "Hardware", "Support"
]

rejection_reasons = [
    "Invalid Documentation",
    "Pricing Mismatch",
    "Duplicate Transaction",
    "Compliance Failure",
    "Credit Limit Exceeded",
    "Incorrect Partner Details"
]

# Generate partner master data
partners = []

for i in range(NUM_PARTNERS):
    partner = {
        "partner_id": 101 + i,
        "partner_name": (
            f"{prefixes[i // 10]} {suffixes[i % 10]}"
        ),
        "region": random.choice(regions),
        "partner_type": random.choice(partner_types),
        "onboarding_date": (
            date(2022, 1, 1)
            + timedelta(days=random.randint(0, 1095))
        ).isoformat(),
        "status": random.choices(
            ["Active", "Inactive"],
            weights=[90, 10]
        )[0]
    }

    partners.append(partner)

# Generate transaction records
transactions = []
start_date = date(2025, 1, 1)

for i in range(NUM_TRANSACTIONS):

    partner = random.choice(partners)
    category = random.choice(categories)

    # Simulated regional performance differences
    status_weights = {
        "APAC": [85, 8, 7],
        "EMEA": [80, 10, 10],
        "AMER": [75, 12, 13]
    }

    status = random.choices(
        ["Completed", "Pending", "Rejected"],
        weights=status_weights[partner["region"]]
    )[0]

    sla = {
        "Cloud": 24,
        "Software": 24,
        "Hardware": 48,
        "Support": 12
    }[category]

    amount_range = {
        "Cloud": (50000, 500000),
        "Software": (20000, 300000),
        "Hardware": (100000, 800000),
        "Support": (10000, 100000)
    }[category]

    if status == "Pending":
        processing_hours = None
    else:
        processing_hours = max(
            1, round(random.gauss(sla * 0.8, sla * 0.4))
        )

    transaction = {
        "transaction_id": 1001 + i,
        "partner_id": partner["partner_id"],
        "transaction_date": (
            start_date
            + timedelta(days=random.randint(0, 364))
        ).isoformat(),
        "product_category": category,
        "transaction_amount": round(
            random.uniform(*amount_range), 2
        ),
        "transaction_status": status,
        "processing_hours": processing_hours,
        "sla_hours": sla,
        "rejection_reason": (
            random.choice(rejection_reasons)
            if status == "Rejected"
            else None
        )
    }

    transactions.append(transaction)

# Export datasets
def export_csv(filename, records):
    filepath = DATA_DIR / filename

    with open(filepath, "w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(
            file,
            fieldnames=records[0].keys()
        )
        writer.writeheader()
        writer.writerows(records)

    print(f"Created {filename}: {len(records):,} records")


export_csv("partners.csv", partners)
export_csv("transactions.csv", transactions)

print("\nDataset generation completed successfully.")