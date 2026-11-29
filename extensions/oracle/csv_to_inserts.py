"""Turn the exported CSVs into an Oracle INSERT script you can paste into Oracle Live SQL.

Usage (from the oracle/ folder):
    python3 csv_to_inserts.py data/distribution_centers.csv distribution_centers > data/load_dc.sql
    python3 csv_to_inserts.py data/products_sample.csv products > data/load_products.sql
    python3 csv_to_inserts.py data/order_items_sample.csv order_items > data/load_order_items.sql

Load order matters because of the foreign keys: distribution_centers, then products, then order_items.
"""
import csv
import re
import sys

NUMBER = re.compile(r"^-?\d+(\.\d+)?$")
TIMESTAMP = re.compile(r"^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$")


def literal(value: str) -> str:
    if value == "":
        return "NULL"
    if NUMBER.match(value):
        return value
    if TIMESTAMP.match(value):
        return f"TIMESTAMP '{value}'"
    return "'" + value.replace("'", "''") + "'"


def main() -> None:
    path, table = sys.argv[1], sys.argv[2]
    with open(path, newline="", encoding="utf-8") as f:
        reader = csv.reader(f)
        header = next(reader)
        cols = ", ".join(header)
        for row in reader:
            values = ", ".join(literal(v) for v in row)
            print(f"INSERT INTO {table} ({cols}) VALUES ({values});")
    print("COMMIT;")


if __name__ == "__main__":
    main()
