WITH source_transactions AS (
    SELECT * FROM {{ source('mzansipay_bronze', 'raw_transactions') }}
),

deduplicated_transactions AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(transaction_id)
            ORDER BY transaction_timestamp ASC
        ) AS rnk
    FROM source_transactions
    WHERE transaction_id IS NOT NULL
)

SELECT
    TRIM(transaction_id) AS transaction_id,
    TRIM(customer_id) AS customer_id,
    TRIM(merchant_id) AS merchant_id,
    CAST(transaction_timestamp AS DATETIME2(0)) AS transaction_timestamp,
    CAST(transaction_timestamp AS DATE) AS transaction_date,
    DATEPART(HOUR, CAST(transaction_timestamp AS DATETIME2(0))) AS transaction_hour,
    CAST(amount_zar AS DECIMAL(12, 2)) AS amount_zar,
    TRIM(payment_channel) AS payment_channel,
    TRIM(status) AS status


FROM deduplicated_transactions
WHERE rnk = 1
