-- Task 2d: average tip for trips where tip is not NULL.
-- AVG already skips NULLs, so the WHERE makes the intent explicit rather than changing the result.
-- In the Jan 2021 file tip_amount is never NULL, so this equals the plain average.

SELECT ROUND(AVG(tip_amount), 2) AS avg_tip
FROM yellow_taxi_trips
WHERE tip_amount IS NOT NULL;
