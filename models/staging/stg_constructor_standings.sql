with source as (
    select * from {{ source('bronze', 'constructor_standings') }}
),

cleaned as (
    select
        "constructorStandingsId"::integer as constructor_standings_id,
        "raceId"::integer as race_id,
        "constructorId"::integer as constructor_id,
        nullif(btrim("points"), '\N')::numeric(7, 2) as points,
        nullif(btrim("position"), '\N')::integer as standing_position,
        nullif(btrim("positionText"), '\N') as position_text,
        nullif(btrim("wins"), '\N')::integer as wins
    from source
)

select * from cleaned

