WITH source_merchants AS(
    SELECT * FROM {{source('mzansipay_bronze','raw_merchants')}}
)
SELECT
    TRIM(merchant_id) AS merchant_id,
    TRIM(merchant_name) AS merchant_name,
    TRIM(category) AS category
    FROM source_merchants
WHERE merchant_id IS NOT NULL
