WITH distinct_dates AS (
    SELECT DISTINCT transaction_date AS date_day
    FROM {{ ref('stg_transactions') }}
    WHERE transaction_date IS NOT NULL
)

SELECT
    CAST(FORMAT(date_day, 'yyyyMMdd') AS INT) AS date_sk,
    date_day AS full_date,
    DATEPART(YEAR, date_day) AS year_num,
    DATEPART(QUARTER, date_day) AS quarter_num,
    DATEPART(MONTH, date_day) AS month_num,
    CAST(DATENAME(MONTH, date_day) AS VARCHAR(20)) AS month_name,
    DATEPART(DAY, date_day) AS day_of_month,
    DATEPART(WEEKDAY, date_day) AS day_of_week_num,
    CAST(DATENAME(WEEKDAY, date_day) AS VARCHAR(20)) AS day_name,
    CASE
        WHEN DATENAME(WEEKDAY, date_day) IN ('Saturday', 'Sunday') THEN CAST(1 AS BIT)
        ELSE CAST(0 AS BIT)
    END AS is_weekend
FROM distinct_dates
