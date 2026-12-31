WITH transactions AS (
    SELECT * FROM {{ ref('stg_transactions') }}
),

customers AS (
    SELECT customer_sk, customer_id FROM {{ ref('dim_customers') }}
),

merchants AS (
    SELECT merchant_sk, merchant_id FROM {{ ref('dim_merchants') }}
),

dates AS (
    SELECT date_sk, full_date FROM {{ ref('dim_dates') }}
)

SELECT
    t.transaction_id,
    c.customer_sk,
    m.merchant_sk,
    d.date_sk,
    t.transaction_timestamp,
    t.transaction_date,
    t.transaction_hour,
    t.amount_zar,
    t.payment_channel,
    CASE
            WHEN LOWER(status) = 'completed' THEN CAST(1 AS BIT)
            ELSE CAST(0 AS BIT)
            END AS is_successful
FROM transactions t
LEFT JOIN customers c ON t.customer_id = c.customer_id
LEFT JOIN merchants m ON t.merchant_id = m.merchant_id
LEFT JOIN dates d ON  t.transaction_date = d.full_date