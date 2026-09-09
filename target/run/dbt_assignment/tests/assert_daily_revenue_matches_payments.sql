
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with mart as (
    select 
        sum(total_payments) as mart_total_payments,
        sum(total_revenue) as mart_total_revenue
    from "analytics"."dev_assignment"."mart_daily_revenue"
),

source_payments as (
    select 
        count(payment_id) as src_total_payments,
        sum(amount) as src_total_revenue
    from "analytics"."dev_assignment"."stg_payments"
)

select *
from mart, source_payments
where mart.mart_total_payments != source_payments.src_total_payments
   or mart.mart_total_revenue != source_payments.src_total_revenue
  
  
      
    ) dbt_internal_test