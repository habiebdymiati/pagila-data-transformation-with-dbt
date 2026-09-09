
      
  
    

  create  table "analytics"."dev_assignment"."snap_customers"
  
  
    as
  
  (
    
    

    select *,
        md5(coalesce(cast(customer_id as varchar ), '')
         || '|' || coalesce(cast(now()::timestamp without time zone as varchar ), '')
        ) as dbt_scd_id,
        now()::timestamp without time zone as dbt_updated_at,
        now()::timestamp without time zone as dbt_valid_from,
        
  
  coalesce(nullif(now()::timestamp without time zone, now()::timestamp without time zone), null)
  as dbt_valid_to
from (
        



select 
    customer_id,
    first_name || ' ' || last_name as customer_name
from "analytics"."dev_assignment"."stg_customers"

    ) sbq



  );
  
  