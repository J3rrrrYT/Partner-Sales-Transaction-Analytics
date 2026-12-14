import csv
from pathlib import Path
from datetime import date
from decimal import Decimal

DATA_DIR = Path(__file__).resolve().parent.parent / "data"


def load_csv(filename):
    with open(DATA_DIR / filename, encoding="utf-8") as file:
        return list(csv.DictReader(file))


partners = load_csv("partners.csv")
transactions = load_csv("transactions.csv")

partner_ids = {p["partner_id"] for p in partners}
transaction_ids = {t["transaction_id"] for t in transactions}

checks = {
    "Partner record count":
        len(partners) == 100,

    "Transaction record count":
        len(transactions) == 10000,

    "Unique partner IDs":
        len(partner_ids) == len(partners),

    "Unique transaction IDs":
        len(transaction_ids) == len(transactions),

    "Valid partner relationships":
        all(t["partner_id"] in partner_ids
            for t in transactions),

    "Valid transaction amounts":
        all(Decimal(t["transaction_amount"]) > 0
            for t in transactions),

    "Valid transaction statuses":
        all(t["transaction_status"] in
            ["Completed", "Pending", "Rejected"]
            for t in transactions),

    "Valid reporting period":
        all(date(2025, 1, 1)
            <= date.fromisoformat(t["transaction_date"])
            <= date(2025, 12, 31)
            for t in transactions),

    "Valid SLA targets":
        all(int(t["sla_hours"]) > 0
            for t in transactions),

    "Valid processing hours":
        all(
            t["processing_hours"] == ""
            if t["transaction_status"] == "Pending"
            else int(t["processing_hours"] or 0) > 0
            for t in transactions
        ),

    "Valid rejection reasons":
        all(
            bool(t["rejection_reason"])
            == (t["transaction_status"] == "Rejected")
            for t in transactions
        ),

    "Mandatory fields complete":
        all(
            all(t[field] for field in [
                "transaction_id", "partner_id",
                "transaction_date", "product_category",
                "transaction_amount", "transaction_status",
                "sla_hours"
            ])
            for t in transactions
        )
}

print("\nDATA QUALITY VALIDATION")
print("=" * 50)

for check, result in checks.items():
    print(f"{check}: {'PASS' if result else 'FAIL'}")

passed = sum(checks.values())
total = len(checks)

print("=" * 50)
print(f"Checks passed: {passed}/{total}")
print(f"Validation score: {passed / total * 100:.2f}%")

if all(checks.values()):
    print("Dataset approved for MySQL import.")
else:
    print("Data quality issues detected.")
    raise SystemExit(1)