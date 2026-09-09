



select 
    customer_id,
    first_name || ' ' || last_name as customer_name
from "analytics"."dev_assignment"."stg_customers"
