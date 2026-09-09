{{ config(materialized='view') }}

select
    payment_id,
    customer_id,
    rental_id,
    staff_id,
    amount,
    payment_date as paid_at
from {{ source('pagila', 'payment') }}
