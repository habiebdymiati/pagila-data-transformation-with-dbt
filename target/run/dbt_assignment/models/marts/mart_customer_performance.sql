
  
    

  create  table "analytics"."dev_assignment"."mart_customer_performance__dbt_tmp"
  
  
    as
  
  (
    

select
    customer_id,
    customer_name,
    total_rentals,
    first_rented_at,
    last_rented_at,
    lifetime_payment_total,
    case 
        when total_rentals = 0 then 0 
        else lifetime_payment_total / total_rentals 
    end as average_payment_value
from "analytics"."dev_assignment"."dim_customers"
  );
  