
  create view "analytics"."dev_assignment"."stg_customers__dbt_tmp"
    
    
  as (
    

select
    customer_id,
    first_name,
    last_name,
    email,
    address_id,
    store_id,
    activebool as is_active,
    create_date as created_at,
    last_update
from "analytics"."public"."customer"
  );