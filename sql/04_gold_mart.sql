-- Dimensi Kendaraan & Spesifikasi
CREATE TABLE IF NOT EXISTS gold.dim_vehicle (
    vehicle_sk BIGSERIAL PRIMARY KEY,
    manufacturer TEXT NOT NULL,
    model TEXT NOT NULL,
    year SMALLINT,
    type TEXT NOT NULL,
    fuel TEXT NOT NULL,
    transmission TEXT NOT NULL,
    drive TEXT NOT NULL,
    cylinders TEXT NOT NULL,
    cylinder_count SMALLINT,
    UNIQUE (manufacturer, model, year, type, fuel, transmission, drive, cylinders)
);

-- Dimensi Lokasi
CREATE TABLE IF NOT EXISTS gold.dim_location (
    location_sk BIGSERIAL PRIMARY KEY,
    region TEXT NOT NULL,
    state TEXT NOT NULL,
    address_city TEXT NOT NULL DEFAULT 'unknown',
    address_state TEXT NOT NULL DEFAULT 'unknown',
    address_postal_code TEXT,
    address_country TEXT NOT NULL DEFAULT 'unknown',
    UNIQUE (region, state, address_city, address_state, address_postal_code, address_country)
);

-- Tabel Fakta Listing Kendaraan
CREATE TABLE IF NOT EXISTS gold.fact_vehicle_listings (
    listing_id BIGINT PRIMARY KEY,
    vehicle_sk BIGINT REFERENCES gold.dim_vehicle (vehicle_sk),
    location_sk BIGINT REFERENCES gold.dim_location (location_sk),
    posting_date TIMESTAMPTZ NOT NULL,
    posting_day DATE NOT NULL,
    seller_type TEXT NOT NULL,
    condition TEXT NOT NULL,
    title_status TEXT NOT NULL,
    paint_color TEXT NOT NULL,
    price NUMERIC(12, 2),
    odometer BIGINT,
    image_count INTEGER NOT NULL DEFAULT 0,
    delivery_available BOOLEAN NOT NULL DEFAULT FALSE,
    odometer_broken BOOLEAN NOT NULL DEFAULT FALSE,
    odometer_rolled_over BOOLEAN NOT NULL DEFAULT FALSE,
    is_clean_listing BOOLEAN NOT NULL DEFAULT TRUE,
    gold_updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Data Mart untuk Looker Studio: Ringkasan Harga & Volume per Merek, Tahun, dan Wilayah
CREATE OR REPLACE VIEW mart.vw_vehicle_market_summary AS
SELECT
    f.posting_day,
    d_loc.state,
    d_loc.region,
    d_loc.address_city AS city,
    d_veh.manufacturer,
    d_veh.model,
    d_veh.year,
    d_veh.type AS vehicle_type,
    d_veh.fuel,
    f.seller_type,
    f.condition,
    f.title_status,
    COUNT(*) AS total_listings,
    COUNT(*) FILTER (WHERE f.is_clean_listing) AS clean_listings,
    AVG(f.price) FILTER (WHERE f.is_clean_listing AND f.price > 0) AS avg_clean_price,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY f.price)
        FILTER (WHERE f.is_clean_listing AND f.price > 0) AS median_clean_price,
    AVG(f.odometer) FILTER (WHERE f.is_clean_listing AND f.odometer >= 0) AS avg_clean_odometer
FROM gold.fact_vehicle_listings f
LEFT JOIN gold.dim_vehicle d_veh
    ON f.vehicle_sk = d_veh.vehicle_sk
LEFT JOIN gold.dim_location d_loc
    ON f.location_sk = d_loc.location_sk
GROUP BY
    f.posting_day,
    d_loc.state,
    d_loc.region,
    d_loc.address_city,
    d_veh.manufacturer,
    d_veh.model,
    d_veh.year,
    d_veh.type,
    d_veh.fuel,
    f.seller_type,
    f.condition,
    f.title_status;