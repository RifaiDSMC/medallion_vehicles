CREATE TABLE IF NOT EXISTS silver.vehicles_clean (
    id BIGINT PRIMARY KEY,
    url TEXT NOT NULL,
    posting_date TIMESTAMPTZ NOT NULL,
    updated_date TIMESTAMPTZ,
    seller_type TEXT NOT NULL DEFAULT 'unknown',
    title TEXT,
    description TEXT,
    price NUMERIC(12, 2),
    year SMALLINT,
    manufacturer TEXT NOT NULL DEFAULT 'unknown',
    model TEXT NOT NULL DEFAULT 'unknown',
    condition TEXT NOT NULL DEFAULT 'unknown',
    cylinders TEXT NOT NULL DEFAULT 'unknown',
    cylinder_count SMALLINT,
    fuel TEXT NOT NULL DEFAULT 'unknown',
    odometer BIGINT,
    title_status TEXT NOT NULL DEFAULT 'unknown',
    transmission TEXT NOT NULL DEFAULT 'unknown',
    vin TEXT,
    drive TEXT NOT NULL DEFAULT 'unknown',
    type TEXT NOT NULL DEFAULT 'unknown',
    paint_color TEXT NOT NULL DEFAULT 'unknown',
    region TEXT NOT NULL DEFAULT 'unknown',
    region_url TEXT,
    state TEXT NOT NULL DEFAULT 'unknown',
    lat NUMERIC(9, 6),
    long NUMERIC(9, 6),
    address_street TEXT,
    address_city TEXT,
    address_state TEXT,
    address_postal_code TEXT,
    address_country TEXT,
    image_url TEXT,
    image_count INTEGER NOT NULL DEFAULT 0,
    delivery_available BOOLEAN NOT NULL DEFAULT FALSE,
    odometer_broken BOOLEAN NOT NULL DEFAULT FALSE,
    odometer_rolled_over BOOLEAN NOT NULL DEFAULT FALSE,
    monthly_payment NUMERIC(12, 2),
    other_attributes TEXT,
    -- Flag kualitas data (soft checks) & audit
    is_valid_price BOOLEAN NOT NULL DEFAULT TRUE,
    is_valid_year BOOLEAN NOT NULL DEFAULT TRUE,
    is_valid_odometer BOOLEAN NOT NULL DEFAULT TRUE,
    is_valid_vin BOOLEAN NOT NULL DEFAULT FALSE,
    dq_flags TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
    bronze_batch_id TEXT NOT NULL,
    silver_processed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_silver_vehicles_posting_date
    ON silver.vehicles_clean (posting_date);

CREATE INDEX IF NOT EXISTS idx_silver_vehicles_mfr_model
    ON silver.vehicles_clean (manufacturer, model);

CREATE INDEX IF NOT EXISTS idx_silver_vehicles_state_city
    ON silver.vehicles_clean (state, address_city);