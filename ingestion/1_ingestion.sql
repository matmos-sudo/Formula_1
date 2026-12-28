\set ON_ERROR_STOP ON
\encoding UTF8

SELECT 'CREATE DATABASE f1_elt_dbt'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'f1_elt_dbt')\gexec

\c f1_elt_dbt

-- Spusti z koreňa projektu:
--   psql -U postgres -h localhost -p 5432 -d postgres -f ingestion/1_ingestion.sql

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.circuits (
    "circuitId" text,
    "circuitRef" text,
    "name" text,
    "location" text,
    "country" text,
    "lat" text,
    "lng" text,
    "alt" text,
    "url" text,
    _source_file_ text DEFAULT 'circuits.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.constructors (
    "constructorId" text,
    "constructorRef" text,
    "name" text,
    "nationality" text,
    "url" text,
    _source_file_ text DEFAULT 'constructors.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.drivers (
    "driverId" text,
    "driverRef" text,
    "number" text,
    "code" text,
    "forename" text,
    "surname" text,
    "dob" text,
    "nationality" text,
    "url" text,
    _source_file_ text DEFAULT 'drivers.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.status (
    "statusId" text,
    "status" text,
    _source_file_ text DEFAULT 'status.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.seasons (
    "year" text,
    "url" text,
    _source_file_ text DEFAULT 'seasons.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.races (
    "raceId" text,
    "year" text,
    "round" text,
    "circuitId" text,
    "name" text,
    "date" text,
    "time" text,
    "url" text,
    "fp1_date" text,
    "fp1_time" text,
    "fp2_date" text,
    "fp2_time" text,
    "fp3_date" text,
    "fp3_time" text,
    "quali_date" text,
    "quali_time" text,
    "sprint_date" text,
    "sprint_time" text,
    _source_file_ text DEFAULT 'races.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.results (
    "resultId" text,
    "raceId" text,
    "driverId" text,
    "constructorId" text,
    "number" text,
    "grid" text,
    "position" text,
    "positionText" text,
    "positionOrder" text,
    "points" text,
    "laps" text,
    "time" text,
    "milliseconds" text,
    "fastestLap" text,
    "rank" text,
    "fastestLapTime" text,
    "fastestLapSpeed" text,
    "statusId" text,
    _source_file_ text DEFAULT 'results.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.qualifying (
    "qualifyId" text,
    "raceId" text,
    "driverId" text,
    "constructorId" text,
    "number" text,
    "position" text,
    "q1" text,
    "q2" text,
    "q3" text,
    _source_file_ text DEFAULT 'qualifying.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.lap_times (
    "raceId" text,
    "driverId" text,
    "lap" text,
    "position" text,
    "time" text,
    "milliseconds" text,
    _source_file_ text DEFAULT 'lap_times.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.pit_stops (
    "raceId" text,
    "driverId" text,
    "stop" text,
    "lap" text,
    "time" text,
    "duration" text,
    "milliseconds" text,
    _source_file_ text DEFAULT 'pit_stops.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.driver_standings (
    "driverStandingsId" text,
    "raceId" text,
    "driverId" text,
    "points" text,
    "position" text,
    "positionText" text,
    "wins" text,
    _source_file_ text DEFAULT 'driver_standings.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.constructor_standings (
    "constructorStandingsId" text,
    "raceId" text,
    "constructorId" text,
    "points" text,
    "position" text,
    "positionText" text,
    "wins" text,
    _source_file_ text DEFAULT 'constructor_standings.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.constructor_results (
    "constructorResultsId" text,
    "raceId" text,
    "constructorId" text,
    "points" text,
    "status" text,
    _source_file_ text DEFAULT 'constructor_results.csv',
    _loaded_at_ timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.sprint_results (
    "resultId" text,
    "raceId" text,
    "driverId" text,
    "constructorId" text,
    "number" text,
    "grid" text,
    "position" text,
    "positionText" text,
    "positionOrder" text,
    "points" text,
    "laps" text,
    "time" text,
    "milliseconds" text,
    "fastestLap" text,
    "fastestLapTime" text,
    "statusId" text,
    _source_file_ text DEFAULT 'sprint_results.csv',
    _loaded_at_ timestamp DEFAULT now()
);

BEGIN;

TRUNCATE TABLE
    bronze.circuits,
    bronze.constructors,
    bronze.drivers,
    bronze.status,
    bronze.seasons,
    bronze.races,
    bronze.results,
    bronze.qualifying,
    bronze.lap_times,
    bronze.pit_stops,
    bronze.driver_standings,
    bronze.constructor_standings,
    bronze.constructor_results,
    bronze.sprint_results;

\COPY bronze.circuits ("circuitId", "circuitRef", "name", "location", "country", "lat", "lng", "alt", "url") FROM 'ingestion/data/circuits.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.constructors ("constructorId", "constructorRef", "name", "nationality", "url") FROM 'ingestion/data/constructors.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.drivers ("driverId", "driverRef", "number", "code", "forename", "surname", "dob", "nationality", "url") FROM 'ingestion/data/drivers.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.status ("statusId", "status") FROM 'ingestion/data/status.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.seasons ("year", "url") FROM 'ingestion/data/seasons.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.races ("raceId", "year", "round", "circuitId", "name", "date", "time", "url", "fp1_date", "fp1_time", "fp2_date", "fp2_time", "fp3_date", "fp3_time", "quali_date", "quali_time", "sprint_date", "sprint_time") FROM 'ingestion/data/races.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.results ("resultId", "raceId", "driverId", "constructorId", "number", "grid", "position", "positionText", "positionOrder", "points", "laps", "time", "milliseconds", "fastestLap", "rank", "fastestLapTime", "fastestLapSpeed", "statusId") FROM 'ingestion/data/results.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.qualifying ("qualifyId", "raceId", "driverId", "constructorId", "number", "position", "q1", "q2", "q3") FROM 'ingestion/data/qualifying.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.lap_times ("raceId", "driverId", "lap", "position", "time", "milliseconds") FROM 'ingestion/data/lap_times.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.pit_stops ("raceId", "driverId", "stop", "lap", "time", "duration", "milliseconds") FROM 'ingestion/data/pit_stops.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.driver_standings ("driverStandingsId", "raceId", "driverId", "points", "position", "positionText", "wins") FROM 'ingestion/data/driver_standings.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.constructor_standings ("constructorStandingsId", "raceId", "constructorId", "points", "position", "positionText", "wins") FROM 'ingestion/data/constructor_standings.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.constructor_results ("constructorResultsId", "raceId", "constructorId", "points", "status") FROM 'ingestion/data/constructor_results.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
\COPY bronze.sprint_results ("resultId", "raceId", "driverId", "constructorId", "number", "grid", "position", "positionText", "positionOrder", "points", "laps", "time", "milliseconds", "fastestLap", "fastestLapTime", "statusId") FROM 'ingestion/data/sprint_results.csv' WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');

COMMIT;

-- Kontrola načítania: 14 tabuliek a 701 433 riadkov.
SELECT table_name, row_count
FROM (
SELECT 'circuits' AS table_name, count(*) AS row_count FROM bronze.circuits
UNION ALL
SELECT 'constructors' AS table_name, count(*) AS row_count FROM bronze.constructors
UNION ALL
SELECT 'drivers' AS table_name, count(*) AS row_count FROM bronze.drivers
UNION ALL
SELECT 'status' AS table_name, count(*) AS row_count FROM bronze.status
UNION ALL
SELECT 'seasons' AS table_name, count(*) AS row_count FROM bronze.seasons
UNION ALL
SELECT 'races' AS table_name, count(*) AS row_count FROM bronze.races
UNION ALL
SELECT 'results' AS table_name, count(*) AS row_count FROM bronze.results
UNION ALL
SELECT 'qualifying' AS table_name, count(*) AS row_count FROM bronze.qualifying
UNION ALL
SELECT 'lap_times' AS table_name, count(*) AS row_count FROM bronze.lap_times
UNION ALL
SELECT 'pit_stops' AS table_name, count(*) AS row_count FROM bronze.pit_stops
UNION ALL
SELECT 'driver_standings' AS table_name, count(*) AS row_count FROM bronze.driver_standings
UNION ALL
SELECT 'constructor_standings' AS table_name, count(*) AS row_count FROM bronze.constructor_standings
UNION ALL
SELECT 'constructor_results' AS table_name, count(*) AS row_count FROM bronze.constructor_results
UNION ALL
SELECT 'sprint_results' AS table_name, count(*) AS row_count FROM bronze.sprint_results
) AS counts
ORDER BY table_name;
