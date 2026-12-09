# Week 01: Shell, Git, Docker, SQL basics

## What was done

| Task | What | Files |
|---|---|---|
| 1. Docker | Postgres 17 + pgAdmin via Docker Compose. Database data lives on the named volume `pgdata`, so it survives `docker compose down` / `up`. | [docker-compose.yml](docker-compose.yml), [sql/persistence_check.sql](sql/persistence_check.sql) |
| 2. SQL | One query per question on the NYC yellow taxi data (January 2021). | [sql/q1_trips_per_day.sql](sql/q1_trips_per_day.sql), [sql/q2_top5_pickup_zones_by_fare.sql](sql/q2_top5_pickup_zones_by_fare.sql), [sql/q3_null_passenger_count.sql](sql/q3_null_passenger_count.sql), [sql/q4_avg_tip_not_null.sql](sql/q4_avg_tip_not_null.sql) |
| 3. Explain it | COUNT(*) vs COUNT(passenger_count). | [below](#task-3-count-vs-countpassenger_count) |
| 4. Git hygiene | One commit per piece of work; `.gitignore` excludes data files and `.env`. | [../.gitignore](../.gitignore) |

Data loading is done in SQL with `COPY` ([sql/00_load_data.sql](sql/00_load_data.sql)), so no Python is needed this week.

## How to run

Needs Docker (Docker Desktop with WSL2 on Windows) and Git. Commands are for PowerShell, run from the `week01/` folder.

**1. Settings.** Create a file called `.env` in `week01/` with these five settings, choosing your own passwords. `.env` is gitignored, so credentials are never pushed to the repo.

```
POSTGRES_USER=root
POSTGRES_PASSWORD=<choose a password>
POSTGRES_DB=ny_taxi
PGADMIN_EMAIL=admin@example.com
PGADMIN_PASSWORD=<choose a password>
```

The commands below assume `POSTGRES_USER=root` and `POSTGRES_DB=ny_taxi`.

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

Run on Postgres 17 in Docker against `yellow_tripdata_2021-01.csv.gz` (1,369,765 rows loaded, 265 zones). Full query output is saved in [results/](results/).

| Question | Result |
|---|---|
| (a) Trips per day, January 2021 | 31 rows, 1,369,741 trips in total. Busiest day Jan 28 (56,444), quietest Jan 1 (24,827). See [results/q1_trips_per_day.txt](results/q1_trips_per_day.txt). |
| (b) Top 5 pickup zones by total fare | See table below |
| (c) Trips with NULL passenger_count | 98,352 |
| (d) Average tip where tip is not NULL | 1.92 |
| Persistence check after down / up | Row written before `docker compose down` was still there after `up`, and all 1,369,765 trips were still loaded. |

**(b) Top 5 pickup zones by total `fare_amount`:**

| Borough | Zone | Total fare | Trips |
|---|---|---:|---:|
| Queens | JFK Airport | 1,384,348.15 | 32,371 |
| Manhattan | Upper East Side North | 667,068.77 | 74,397 |
| Manhattan | Upper East Side South | 624,391.14 | 73,029 |
| Queens | LaGuardia Airport | 480,249.81 | 16,907 |
| Manhattan | Lenox Hill East | 474,855.89 | 41,621 |

## Findings from checking the data
Data contains missing passenger_count.

## Task 3: COUNT(*) vs COUNT(passenger_count)

Count(*) counts every row in the table irrespective of the value in the columns , while Count(passenger_count) counts only the rows where the column has non-null values. In the dataset there are 98352 trips with Null Passenger_count hence Count(*) shows more numbers than count(passenger_count).

## What broke

- Docker needed admin rights to install. The admin first installed Docker Desktop without WSL2, so it showed "Docker Desktop is unable to start". It worked after WSL2 was installed and the laptop restarted. That is why I was unable to submit it last week.

## Reflection

1. Setting up the environment and understanding how things work after a long time was challenging. I think first exercise is all about knowing how to setup packages for DE workflow so it should also contain the guidelines. In the coming weeks I am curious to know where these exercises will help in day to day DE tasks.
