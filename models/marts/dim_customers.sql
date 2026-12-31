SELECT
ROW_NUMBER() OVER(ORDER BY customer_id) AS customer_sk,
customer_id,
full_name,
province,
account_tier,
signup_date,
is_active
FROM {{ref('stg_customers')}}