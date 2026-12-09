-- Task 2c: number of trips with a NULL passenger_count.
-- Must use IS NULL: "passenger_count = NULL" is never true, because NULL means "unknown".

SELECT COUNT(*) AS trips_with_null_passenger_count
FROM yellow_taxi_trips
WHERE passenger_count IS NULL;
