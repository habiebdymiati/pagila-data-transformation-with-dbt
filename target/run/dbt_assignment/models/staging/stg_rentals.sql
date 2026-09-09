
  create view "analytics"."dev_assignment"."stg_rentals__dbt_tmp"
    
    
  as (
    

select
    rental_id,
    customer_id,
    inventory_id,
    staff_id,
    rental_date as rented_at,
    return_date as returned_at
from "analytics"."public"."rental"
  );