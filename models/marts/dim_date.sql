SELECT
    TO_CHAR(spine.full_date, 'YYYYMMDD')::INT AS date_key,
    spine.full_date,
    EXTRACT(YEAR FROM spine.full_date)::INT AS year,
    EXTRACT(QUARTER FROM spine.full_date)::INT AS quarter,
    EXTRACT(MONTH FROM spine.full_date)::INT AS month,
    (
        ARRAY[
            'January', 'February', 'March', 'April', 'May', 'June',
            'July', 'August', 'September', 'October', 'November', 'December'
        ]
    )[EXTRACT(MONTH FROM spine.full_date)::INT] AS month_name,
    EXTRACT(DAY FROM spine.full_date)::INT AS day_of_month,
    EXTRACT(ISODOW FROM spine.full_date)::INT AS iso_day_of_week,
    (
        ARRAY[
            'Monday', 'Tuesday', 'Wednesday', 'Thursday',
            'Friday', 'Saturday', 'Sunday'
        ]
    )[EXTRACT(ISODOW FROM spine.full_date)::INT] AS day_name,
    EXTRACT(ISODOW FROM spine.full_date) IN (6, 7) AS is_weekend,
    TO_CHAR(spine.full_date, 'YYYY-MM') AS year_month
FROM (
    SELECT (bounds.start_date + gs.day_offset)::DATE AS full_date
    FROM (
        SELECT
            DATE_TRUNC('year', MIN(race_date))::DATE AS start_date,
            (DATE_TRUNC('year', MAX(race_date)) + INTERVAL '1 year - 1 day')::DATE AS end_date
        FROM {{ ref('stg_races') }}
    ) bounds
    CROSS JOIN LATERAL GENERATE_SERIES(
        0,
        bounds.end_date - bounds.start_date
    ) AS gs(day_offset)
) spine
