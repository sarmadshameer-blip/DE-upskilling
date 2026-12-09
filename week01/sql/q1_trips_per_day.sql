-- Task 2a: trips per day for January 2021.
-- The file has a few rows with wrong dates (2008, 2009, Dec 2020, Feb 2021), so filter explicitly.
-- Half-open range (>= Jan 1, < Feb 1) includes every time on Jan 31 and keeps the column
-- un-wrapped in the WHERE, so an index on the pickup time could be used.

SELECT
    CAST(tpep_pickup_datetime AS DATE) AS trip_date,
    COUNT(*)                           AS trips
FROM yellow_taxi_trips
WHERE tpep_pickup_datetime >= '2021-01-01'
  AND tpep_pickup_datetime <  '2021-02-01'
GROUP BY trip_date
ORDER BY trip_date;
