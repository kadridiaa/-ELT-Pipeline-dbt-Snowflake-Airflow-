"""Génère les tables TPC-H dans DuckDB, avec les mêmes noms que la base d'exemple Snowflake.

Usage : python scripts/load_tpch_duckdb.py [facteur d'échelle, 0.1 par défaut]
"""
import sys
from pathlib import Path

import duckdb

SCHEMA = "tpch_sf1"


def main(scale: float) -> None:
    folder = Path(__file__).resolve().parents[1] / "local"
    folder.mkdir(exist_ok=True)
    path = folder / "snowflake_sample_data.duckdb"
    path.unlink(missing_ok=True)
    with duckdb.connect(str(path)) as con:
        con.execute("install tpch; load tpch;")
        con.execute(f"create schema {SCHEMA}")
        con.execute(f"call dbgen(sf={scale}, schema='{SCHEMA}')")
        for table in ("customer", "nation", "region", "orders", "lineitem"):
            count = con.execute(f"select count(*) from {SCHEMA}.{table}").fetchone()[0]
            print(f"{table}: {count:,} lignes")


if __name__ == "__main__":
    main(float(sys.argv[1]) if len(sys.argv) > 1 else 0.1)
