# Week 01: Shell, Git, Docker, SQL basics

## What was done

| Task | What | Files |
|---|---|---|
| 1. Docker | Postgres 17 + pgAdmin via Docker Compose. Database data lives on the named volume `pgdata`, so it survives `docker compose down` / `up`. | [docker-compose.yml](docker-compose.yml), [.env.example](.env.example), [sql/persistence_check.sql](sql/persistence_check.sql) |
| 2. SQL | One query per question on the NYC yellow taxi data (January 2021). | [sql/q1_trips_per_day.sql](sql/q1_trips_per_day.sql), [sql/q2_top5_pickup_zones_by_fare.sql](sql/q2_top5_pickup_zones_by_fare.sql), [sql/q3_null_passenger_count.sql](sql/q3_null_passenger_count.sql), [sql/q4_avg_tip_not_null.sql](sql/q4_avg_tip_not_null.sql) |
| 3. Explain it | COUNT(*) vs COUNT(passenger_count). | [below](#task-3-count-vs-countpassenger_count) |
| 4. Git hygiene | One commit per piece of work; `.gitignore` excludes data files and `.env`. | [../.gitignore](../.gitignore) |

Data loading is done in SQL with `COPY` ([sql/00_load_data.sql](sql/00_load_data.sql)), so no Python is needed this week.

## How to run

Needs Docker (Docker Desktop with WSL2 on Windows) and Git. Commands are for PowerShell, run from the `week01/` folder.

**1. Settings.** Copy the example and change the passwords:

```powershell
Copy-Item .env.example .env
```

**2. Data.** Download into `week01/data/` (gitignored, not in the repo):

```powershell
New-Item -ItemType Directory -Force data
Invoke-WebRequest https://github.com/DataTalksClub/nyc-tlc-data/releases/download/yellow/yellow_tripdata_2021-01.csv.gz -OutFile data/yellow_tripdata_2021-01.csv.gz
Invoke-WebRequest https://github.com/DataTalksClub/nyc-tlc-data/releases/download/misc/taxi_zone_lookup.csv -OutFile data/taxi_zone_lookup.csv
```

**3. Start Postgres and pgAdmin:**

```powershell
docker compose up -d
```

pgAdmin is at http://localhost:8080 (log in with `PGADMIN_EMAIL` / `PGADMIN_PASSWORD` from `.env`). To connect it to the database, add a server with host `postgres`, port `5432`, and the Postgres user and password from `.env`.

**4. Load the data** (expect 1,369,765 trips and 265 zones):

```powershell
docker compose exec postgres psql -U root -d ny_taxi -f /sql/00_load_data.sql
```

**5. Run the queries:**

```powershell
docker compose exec postgres psql -U root -d ny_taxi -f /sql/q1_trips_per_day.sql
docker compose exec postgres psql -U root -d ny_taxi -f /sql/q2_top5_pickup_zones_by_fare.sql
docker compose exec postgres psql -U root -d ny_taxi -f /sql/q3_null_passenger_count.sql
docker compose exec postgres psql -U root -d ny_taxi -f /sql/q4_avg_tip_not_null.sql
```

**6. Prove data survives down / up (Task 1):**

```powershell
docker compose exec postgres psql -U root -d ny_taxi -f /sql/persistence_check.sql
docker compose down
docker compose up -d
docker compose exec postgres psql -U root -d ny_taxi -c "SELECT * FROM persistence_check;"
```

The row written before `down` is still there after `up`, because it lives on the `pgdata` volume, not in the container. (`docker compose down -v` would delete the volume and the data with it.)

## Results

_To be filled in after running against Postgres._

| Question | Result |
|---|---|
| (a) Trips per day, January 2021 | |
| (b) Top 5 pickup zones by total fare | |
| (c) Trips with NULL passenger_count | |
| (d) Average tip where tip is not NULL | |
| Persistence check after down / up | |

## Findings from checking the data

<!-- Write your own findings here. Things you checked in the raw CSV before writing the queries are worth noting. -->

## Task 3: COUNT(*) vs COUNT(passenger_count)

<!-- Two sentences, in your own words. -->

## What broke

- Docker could not be installed yet: installing WSL2 and Docker Desktop needs admin rights on my laptop, and I have asked the admin to install them. Because of that, the compose file and SQL are written but have not been run yet.
<!-- Add anything else that went wrong, and how you got past it. -->

## Reflection

<!-- Five lines, in your own words:
1. What was hard
2. ...
3. What I would do differently
4. ...
5. One question for the mentor
-->
