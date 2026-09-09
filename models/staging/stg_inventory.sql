{{ config(materialized='view') }}

select
    inventory_id,
    film_id,
    store_id
from {{ source('pagila', 'inventory') }}
