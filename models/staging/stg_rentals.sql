{{ config(materialized='view') }}

select
    rental_id,
    customer_id,
    inventory_id,
    staff_id,
    rental_date as rented_at,
    return_date as returned_at
from {{ source('pagila', 'rental') }}
