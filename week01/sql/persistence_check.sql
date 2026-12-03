-- Task 1 proof: data survives `docker compose down` then `up`.
-- Step 1 (before down): run the CREATE + INSERT part.
-- Step 2: docker compose down   (no -v!)   then   docker compose up -d
-- Step 3 (after up): run the SELECT again. The row and its timestamp should still be there.

CREATE TABLE IF NOT EXISTS persistence_check (
    id          SERIAL PRIMARY KEY,
    note        TEXT,
    created_at  TIMESTAMP DEFAULT now()
);

INSERT INTO persistence_check (note) VALUES ('written before docker compose down');

SELECT * FROM persistence_check ORDER BY id;
