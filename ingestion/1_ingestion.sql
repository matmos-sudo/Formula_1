\set ON_ERROR_STOP ON
\encoding UTF8

SELECT 'CREATE DATABASE f1_elt_dbt'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'f1_elt_dbt')\gexec

\c f1_elt_dbt

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.circuits (
    "circuitId" TEXT,
    "circuitRef" TEXT,
    "name" TEXT,
    "location" TEXT,
    "country" TEXT,
    "lat" TEXT,
    "lng" TEXT,
    "alt" TEXT,
    "url" TEXT,
    _source_file_ TEXT DEFAULT 'circuits.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.constructors (
    "constructorId" TEXT,
    "constructorRef" TEXT,
    "name" TEXT,
    "nationality" TEXT,
    "url" TEXT,
    _source_file_ TEXT DEFAULT 'constructors.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.drivers (
    "driverId" TEXT,
    "driverRef" TEXT,
    "number" TEXT,
    "code" TEXT,
    "forename" TEXT,
    "surname" TEXT,
    "dob" TEXT,
    "nationality" TEXT,
    "url" TEXT,
    _source_file_ TEXT DEFAULT 'drivers.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.status (
    "statusId" TEXT,
    "status" TEXT,
    _source_file_ TEXT DEFAULT 'status.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.seasons (
    "year" TEXT,
    "url" TEXT,
    _source_file_ TEXT DEFAULT 'seasons.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.races (
    "raceId" TEXT,
    "year" TEXT,
    "round" TEXT,
    "circuitId" TEXT,
    "name" TEXT,
    "date" TEXT,
    "time" TEXT,
    "url" TEXT,
    "fp1_date" TEXT,
    "fp1_time" TEXT,
    "fp2_date" TEXT,
    "fp2_time" TEXT,
    "fp3_date" TEXT,
    "fp3_time" TEXT,
    "quali_date" TEXT,
    "quali_time" TEXT,
    "sprint_date" TEXT,
    "sprint_time" TEXT,
    _source_file_ TEXT DEFAULT 'races.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.results (
    "resultId" TEXT,
    "raceId" TEXT,
    "driverId" TEXT,
    "constructorId" TEXT,
    "number" TEXT,
    "grid" TEXT,
    "position" TEXT,
    "positionText" TEXT,
    "positionOrder" TEXT,
    "points" TEXT,
    "laps" TEXT,
    "time" TEXT,
    "milliseconds" TEXT,
    "fastestLap" TEXT,
    "rank" TEXT,
    "fastestLapTime" TEXT,
    "fastestLapSpeed" TEXT,
    "statusId" TEXT,
    _source_file_ TEXT DEFAULT 'results.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.qualifying (
    "qualifyId" TEXT,
    "raceId" TEXT,
    "driverId" TEXT,
    "constructorId" TEXT,
    "number" TEXT,
    "position" TEXT,
    "q1" TEXT,
    "q2" TEXT,
    "q3" TEXT,
    _source_file_ TEXT DEFAULT 'qualifying.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.lap_times (
    "raceId" TEXT,
    "driverId" TEXT,
    "lap" TEXT,
    "position" TEXT,
    "time" TEXT,
    "milliseconds" TEXT,
    _source_file_ TEXT DEFAULT 'lap_times.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.pit_stops (
    "raceId" TEXT,
    "driverId" TEXT,
    "stop" TEXT,
    "lap" TEXT,
    "time" TEXT,
    "duration" TEXT,
    "milliseconds" TEXT,
    _source_file_ TEXT DEFAULT 'pit_stops.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.driver_standings (
    "driverStandingsId" TEXT,
    "raceId" TEXT,
    "driverId" TEXT,
    "points" TEXT,
    "position" TEXT,
    "positionText" TEXT,
    "wins" TEXT,
    _source_file_ TEXT DEFAULT 'driver_standings.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.constructor_standings (
    "constructorStandingsId" TEXT,
    "raceId" TEXT,
    "constructorId" TEXT,
    "points" TEXT,
    "position" TEXT,
    "positionText" TEXT,
    "wins" TEXT,
    _source_file_ TEXT DEFAULT 'constructor_standings.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.constructor_results (
    "constructorResultsId" TEXT,
    "raceId" TEXT,
    "constructorId" TEXT,
    "points" TEXT,
    "status" TEXT,
    _source_file_ TEXT DEFAULT 'constructor_results.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.sprint_results (
    "resultId" TEXT,
    "raceId" TEXT,
    "driverId" TEXT,
    "constructorId" TEXT,
    "number" TEXT,
    "grid" TEXT,
    "position" TEXT,
    "positionText" TEXT,
    "positionOrder" TEXT,
    "points" TEXT,
    "laps" TEXT,
    "time" TEXT,
    "milliseconds" TEXT,
    "fastestLap" TEXT,
    "fastestLapTime" TEXT,
    "statusId" TEXT,
    _source_file_ TEXT DEFAULT 'sprint_results.csv',
    _loaded_at_ TIMESTAMP DEFAULT now()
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

SELECT table_name, row_count
FROM (
SELECT 'circuits' AS table_name, COUNT(*) AS row_count FROM bronze.circuits
UNION ALL
SELECT 'constructors' AS table_name, COUNT(*) AS row_count FROM bronze.constructors
UNION ALL
SELECT 'drivers' AS table_name, COUNT(*) AS row_count FROM bronze.drivers
UNION ALL
SELECT 'status' AS table_name, COUNT(*) AS row_count FROM bronze.status
UNION ALL
SELECT 'seasons' AS table_name, COUNT(*) AS row_count FROM bronze.seasons
UNION ALL
SELECT 'races' AS table_name, COUNT(*) AS row_count FROM bronze.races
UNION ALL
SELECT 'results' AS table_name, COUNT(*) AS row_count FROM bronze.results
UNION ALL
SELECT 'qualifying' AS table_name, COUNT(*) AS row_count FROM bronze.qualifying
UNION ALL
SELECT 'lap_times' AS table_name, COUNT(*) AS row_count FROM bronze.lap_times
UNION ALL
SELECT 'pit_stops' AS table_name, COUNT(*) AS row_count FROM bronze.pit_stops
UNION ALL
SELECT 'driver_standings' AS table_name, COUNT(*) AS row_count FROM bronze.driver_standings
UNION ALL
SELECT 'constructor_standings' AS table_name, COUNT(*) AS row_count FROM bronze.constructor_standings
UNION ALL
SELECT 'constructor_results' AS table_name, COUNT(*) AS row_count FROM bronze.constructor_results
UNION ALL
SELECT 'sprint_results' AS table_name, COUNT(*) AS row_count FROM bronze.sprint_results
) AS counts
ORDER BY table_name;
