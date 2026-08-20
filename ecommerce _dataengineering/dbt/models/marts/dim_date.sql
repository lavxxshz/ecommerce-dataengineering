{{
    config(
        materialized='table',
        schema='analytics'
    )
}}

WITH date_spine AS (
    SELECT
        generate_series(
            DATE '2020-01-01',
            DATE '2026-12-31',
            INTERVAL '1 day'
        )::DATE as date
)

SELECT
    ROW_NUMBER() OVER (ORDER BY date) as date_key,
    date,
    EXTRACT(YEAR FROM date)::INTEGER as year,
    EXTRACT(QUARTER FROM date)::INTEGER as quarter,
    EXTRACT(MONTH FROM date)::INTEGER as month,
    TO_CHAR(date, 'Month') as month_name,
    EXTRACT(WEEK FROM date)::INTEGER as week,
    EXTRACT(DAY FROM date)::INTEGER as day,
    EXTRACT(DOW FROM date)::INTEGER as day_of_week,
    TO_CHAR(date, 'Day') as day_name,
    CASE WHEN EXTRACT(DOW FROM date) IN (0, 6) THEN TRUE ELSE FALSE END as is_weekend,
    FALSE as is_holiday
FROM date_spine
