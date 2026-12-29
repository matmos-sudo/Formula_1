SELECT
    "constructorStandingsId"::INT AS constructor_standings_id,
    "raceId"::INT AS race_id,
    "constructorId"::INT AS constructor_id,
    TRIM("points")::NUMERIC(7, 2) AS points,
    TRIM("position")::INT AS standing_position,
    TRIM("positionText") AS position_text,
    TRIM("wins")::INT AS wins
FROM {{ source('bronze', 'constructor_standings') }}
