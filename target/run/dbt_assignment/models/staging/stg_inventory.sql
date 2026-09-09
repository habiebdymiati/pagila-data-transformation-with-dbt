
  create view "analytics"."dev_assignment"."stg_inventory__dbt_tmp"
    
    
  as (
    

select
    inventory_id,
    film_id,
    store_id
from "analytics"."public"."inventory"
  );