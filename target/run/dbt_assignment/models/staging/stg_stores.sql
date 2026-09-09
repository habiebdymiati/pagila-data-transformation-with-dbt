
  create view "analytics"."dev_assignment"."stg_stores__dbt_tmp"
    
    
  as (
    

select
    store_id,
    manager_staff_id,
    address_id
from "analytics"."public"."store"
  );