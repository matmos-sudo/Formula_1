SELECT
    "driverStandingsId"::INT AS driver_standings_id,
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    NULLIF(TRIM("points"), '\N')::NUMERIC(7, 2) AS points,
    NULLIF(TRIM("position"), '\N')::INT AS standing_position,
    NULLIF(TRIM("positionText"), '\N') AS position_text,
    NULLIF(TRIM("wins"), '\N')::INT AS wins
FROM {{ source('bronze', 'driver_standings') }}
