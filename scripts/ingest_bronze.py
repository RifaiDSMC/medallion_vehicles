from datetime import datetime, timezone
import os
from pathlib import Path
import time
from dotenv import load_dotenv
import pandas as pd
from sqlalchemy import create_engine, text

load_dotenv()

DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "medallion_vehicles")
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "12345678")

if not DB_PASSWORD:
  raise ValueError("DB_PASSWORD belum diisi di file .env")

db_url = f"postgresql+psycopg2://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
engine = create_engine(db_url)

csv_path = Path("data_csv/vehicles.csv")
if not csv_path.exists():
  raise FileNotFoundError(f"File tidak ditemukan: {csv_path.resolve()}")

chunksize = 25_000
run_ts = datetime.now(timezone.utc)
run_id = run_ts.strftime("batch_%Y%m%d_%H%M%S")

bronze_cols = [
    "id",
    "url",
    "region",
    "region_url",
    "price",
    "year",
    "manufacturer",
    "model",
    "condition",
    "cylinders",
    "fuel",
    "odometer",
    "title_status",
    "transmission",
    "vin",
    "drive",
    "size",
    "type",
    "paint_color",
    "image_url",
    "description",
    "county",
    "state",
    "lat",
    "long",
    "posting_date",
    "seller_type",
    "title",
    "updated_date",
    "address_street",
    "address_city",
    "address_state",
    "address_postal_code",
    "address_country",
    "image_count",
    "image_urls",
    "delivery_available",
    "odometer_broken",
    "odometer_rolled_over",
    "monthly_payment",
    "other_attributes",
]

start_time = time.time()
total_rows = 0

print(f"Mulai ingest '{csv_path.name}' | run_id={run_id}")

try:
  reader = pd.read_csv(
      csv_path,
      dtype=str,
      keep_default_na=True,
      chunksize=chunksize,
      low_memory=False,
  )

  for chunk_idx, chunk in enumerate(reader):
    chunk.columns = [c.strip().lower() for c in chunk.columns]

    for col in bronze_cols:
      if col not in chunk.columns:
        chunk[col] = pd.NA

    df_bronze = chunk[bronze_cols].copy()
    df_bronze["batch_id"] = f"{run_id}_c{chunk_idx:04d}"
    df_bronze["source_file"] = csv_path.name
    df_bronze["ingested_at"] = run_ts

    df_bronze.to_sql(
        name="craigslist_vehicles",
        con=engine,
        schema="bronze",
        if_exists="append",
        index=False,
        method="multi",
        chunksize=5_000,
    )

    n_rows = len(df_bronze)
    total_rows += n_rows
    elapsed = time.time() - start_time
    print(
        f"[Chunk {chunk_idx:04d}] +{n_rows:,} baris | Total: {total_rows:,}"
        f" baris | Waktu: {elapsed:.1f}s"
    )

  with engine.connect() as conn:
    db_run_count = conn.execute(
        text("""
                SELECT COUNT(*)
                FROM bronze.craigslist_vehicles
                WHERE source_file = :source_file
                  AND batch_id LIKE :batch_pattern
            """),
        {"source_file": csv_path.name, "batch_pattern": f"{run_id}_%"},
    ).scalar_one()

  total_elapsed = time.time() - start_time
  print("-" * 55)
  print(f"Selesai dalam {total_elapsed:.1f} detik.")
  print(f"Baris diproses Python : {total_rows:,}")
  print(f"Baris tercatat di DB  : {db_run_count:,}")

except Exception as exc:
  print(f"\n[ERROR] Ingest terhenti pada run_id={run_id}: {exc}")
  print(
      "Cek batch_id yang sudah masuk di PostgreSQL sebelum menjalankan ulang."
  )
  raise