import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
OUTPUT = ROOT / "sql" / "02_import_data.sql"


def sql_value(value):
    if value == "":
        return "NULL"
    return "'" + value.replace("'", "''") + "'"


with open(OUTPUT, "w", encoding="utf-8") as out:

    out.write("USE partner_analytics;\n")
    out.write("START TRANSACTION;\n\n")

    # Remove existing practice records
    out.write("DELETE FROM transactions;\n")
    out.write("DELETE FROM partners;\n\n")

    for table in ["partners", "transactions"]:

        with open(DATA / f"{table}.csv",
                  encoding="utf-8") as file:

            reader = csv.DictReader(file)
            columns = ", ".join(reader.fieldnames)
            rows = list(reader)

            # Import records in batches
            for i in range(0, len(rows), 500):

                batch = rows[i:i + 500]

                values = [
                    "(" + ", ".join(
                        sql_value(v) for v in row.values()
                    ) + ")"
                    for row in batch
                ]

                out.write(
                    f"INSERT INTO {table} ({columns}) VALUES\n"
                    + ",\n".join(values)
                    + ";\n\n"
                )

            print(f"Prepared {len(rows):,} {table} records")

    out.write("COMMIT;\n\n")

    out.write(
        "SELECT COUNT(*) AS total_partners FROM partners;\n"
    )

    out.write(
        "SELECT COUNT(*) AS total_transactions "
        "FROM transactions;\n"
    )

print(f"\nSQL import script created: {OUTPUT.name}")