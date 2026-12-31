WITH source_customers AS(
    SELECT * FROM {{source('mzansipay_bronze','raw_customers')}}
)

SELECT
    TRIM(customer_id) AS customer_id,
    CONCAT(TRIM(first_name),' ',TRIM(last_name)) AS full_name,
    CASE
        WHEN TRIM(COALESCE(province, '')) = '' THEN 'Unknown'
        WHEN UPPER(TRIM(province)) = 'KZN' THEN 'KwaZulu-Natal'
        WHEN UPPER(TRIM(province)) = 'KWAZULU-NATAL' THEN 'KwaZulu-Natal'
        WHEN UPPER(TRIM(province)) = 'GP' THEN 'Gauteng'
        WHEN UPPER(TRIM(province)) = 'GAUTENG' THEN 'Gauteng'
        WHEN UPPER(TRIM(province)) = 'WC' THEN 'Western Cape'
        WHEN UPPER(TRIM(province)) = 'WESTERN CAPE' THEN 'Western Cape'
        WHEN UPPER(TRIM(province)) = 'EC' THEN 'Eastern Cape'
        WHEN UPPER(TRIM(province)) = 'EASTERN CAPE' THEN 'Eastern Cape'
        ELSE TRIM(province)
    END AS province,
    (TRIM(account_tier)) AS account_tier,
    CAST(signup_date AS DATE) AS signup_date,
    CAST(is_active AS BIT) AS is_active
FROM source_customers
WHERE customer_id IS NOT NULL