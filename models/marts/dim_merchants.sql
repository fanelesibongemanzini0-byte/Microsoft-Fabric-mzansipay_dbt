SELECT
ROW_NUMBER() OVER(ORDER BY merchant_id) AS merchant_sk,
merchant_id,
merchant_name,
category
FROM {{ref('stg_merchants_typo')}}