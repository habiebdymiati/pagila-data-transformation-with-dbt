
  
    

  create  table "analytics"."dev_assignment"."mart_daily_revenue__dbt_tmp"
  
  
    as
  
  (
    

select
    paid_date,
    store_id,
    count(payment_id) as total_payments,
    count(distinct customer_id) as unique_customers,
    sum(amount) as total_revenue
from "analytics"."dev_assignment"."fact_payments"
group by 1, 2
  );
  