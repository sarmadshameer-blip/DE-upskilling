-- Loads the NYC taxi data into Postgres.
-- Run from week01/:
--   docker compose exec postgres psql -U root -d ny_taxi -f /sql/00_load_data.sql
-- Expects these files in week01/data/ (mounted at /data in the container):
--   yellow_tripdata_2021-01.csv.gz   from https://github.com/DataTalksClub/nyc-tlc-data/releases/tag/yellow
--   taxi_zone_lookup.csv             from https://github.com/DataTalksClub/nyc-tlc-data/releases/tag/misc
-- Safe to re-run: it drops and recreates both tables.

\timing on

DROP TABLE IF EXISTS yellow_taxi_trips;
CREATE TABLE yellow_taxi_trips (
    vendor_id              INTEGER,
    tpep_pickup_datetime   TIMESTAMP,
    tpep_dropoff_datetime  TIMESTAMP,
    passenger_count        INTEGER,      -- can be NULL (blank in the CSV)
    trip_distance          NUMERIC(10, 2),
    ratecode_id            INTEGER,
    store_and_fwd_flag     CHAR(1),
    pu_location_id         INTEGER,      -- pickup zone, joins to zones.location_id
    do_location_id         INTEGER,      -- dropoff zone
    payment_type           INTEGER,
    fare_amount            NUMERIC(10, 2),
    extra                  NUMERIC(10, 2),
    mta_tax                NUMERIC(10, 2),
    tip_amount             NUMERIC(10, 2),
    tolls_amount           NUMERIC(10, 2),
    improvement_surcharge  NUMERIC(10, 2),
    total_amount           NUMERIC(10, 2),
    congestion_surcharge   NUMERIC(10, 2)
);

-- CSV columns map to table columns by position. In CSV mode an empty field becomes NULL.
-- FROM PROGRAM lets Postgres unzip the .gz file itself, inside the container.
COPY yellow_taxi_trips
FROM PROGRAM 'gunzip -c /data/yellow_tripdata_2021-01.csv.gz'
WITH (FORMAT csv, HEADER true);

DROP TABLE IF EXISTS zones;
CREATE TABLE zones (
    location_id   INTEGER PRIMARY KEY,
    borough       TEXT,
    zone          TEXT,
    service_zone  TEXT
);

COPY zones
FROM '/data/taxi_zone_lookup.csv'
WITH (FORMAT csv, HEADER true);

-- Sanity check: expect 1369765 trips and 265 zones.
SELECT 'yellow_taxi_trips' AS table_name, COUNT(*) AS row_count FROM yellow_taxi_trips
UNION ALL
SELECT 'zones', COUNT(*) FROM zones;
