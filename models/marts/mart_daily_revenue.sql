{{ config(materialized='table') }}

select
    paid_date,
    store_id,
    count(payment_id) as total_payments,
    count(distinct customer_id) as unique_customers,
    sum(amount) as total_revenue
from {{ ref('fact_payments') }}
group by 1, 2
