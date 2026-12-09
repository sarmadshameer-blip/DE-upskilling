-- Task 2b: top 5 pickup zones by total fare.
-- "Fare" = fare_amount (the metered fare). total_amount would also include tips, tolls and taxes.
-- Join trips to the zone lookup so we show zone names, not just IDs.

SELECT
    z.borough,
    z.zone,
    SUM(t.fare_amount) AS total_fare,
    COUNT(*)           AS trips
FROM yellow_taxi_trips AS t
JOIN zones AS z
  ON z.location_id = t.pu_location_id
GROUP BY z.borough, z.zone
ORDER BY total_fare DESC
LIMIT 5;
