SELECT
    TO_CHAR(d.full_date, 'YYYYMMDD')::INT AS date_key,
    d.full_date,
    EXTRACT(YEAR FROM d.full_date)::INT AS year,
    EXTRACT(QUARTER FROM d.full_date)::INT AS quarter,
    EXTRACT(MONTH FROM d.full_date)::INT AS month,
    TO_CHAR(d.full_date, 'FMMonth') AS month_name,
    EXTRACT(DAY FROM d.full_date)::INT AS day_of_month,
    EXTRACT(ISODOW FROM d.full_date)::INT AS iso_day_of_week,
    TO_CHAR(d.full_date, 'FMDay') AS day_name,
    EXTRACT(ISODOW FROM d.full_date) IN (6, 7) AS is_weekend,
    TO_CHAR(d.full_date, 'YYYY-MM') AS year_month
FROM (
    SELECT (DATE '1950-01-01' + gs.day_offset)::DATE AS full_date
    FROM GENERATE_SERIES(
        0,
        DATE '2024-12-31' - DATE '1950-01-01'
    ) AS gs(day_offset)
) d
