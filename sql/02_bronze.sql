CREATE TABLE IF NOT EXISTS bronze.craigslist_vehicles (
    id TEXT,
    url TEXT,
    region TEXT,
    region_url TEXT,
    price TEXT,
    year TEXT,
    manufacturer TEXT,
    model TEXT,
    condition TEXT,
    cylinders TEXT,
    fuel TEXT,
    odometer TEXT,
    title_status TEXT,
    transmission TEXT,
    vin TEXT,
    drive TEXT,
    size TEXT,
    type TEXT,
    paint_color TEXT,
    image_url TEXT,
    description TEXT,
    county TEXT,
    state TEXT,
    lat TEXT,
    long TEXT,
    posting_date TEXT,
    seller_type TEXT,
    title TEXT,
    updated_date TEXT,
    address_street TEXT,
    address_city TEXT,
    address_state TEXT,
    address_postal_code TEXT,
    address_country TEXT,
    image_count TEXT,
    image_urls TEXT,
    delivery_available TEXT,
    odometer_broken TEXT,
    odometer_rolled_over TEXT,
    monthly_payment TEXT,
    other_attributes TEXT,
    -- Metadata ingest
    batch_id TEXT NOT NULL,
    source_file TEXT NOT NULL,
    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_bronze_vehicles_id
    ON bronze.craigslist_vehicles (id);

CREATE INDEX IF NOT EXISTS idx_bronze_vehicles_batch_id
    ON bronze.craigslist_vehicles (batch_id);