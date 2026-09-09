
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with mart as (
    select 
        sum(total_rentals) as mart_total_rentals,
        sum(lifetime_payment_total) as mart_lifetime_payments
    from "analytics"."dev_assignment"."mart_customer_performance"
),

source_rentals as (
    select count(rental_id) as src_total_rentals from "analytics"."dev_assignment"."stg_rentals"
),

source_payments as (
    select sum(amount) as src_lifetime_payments from "analytics"."dev_assignment"."stg_payments"
)

select *
from mart, source_rentals, source_payments
where mart.mart_total_rentals != source_rentals.src_total_rentals
   or mart.mart_lifetime_payments != source_payments.src_lifetime_payments
  
  
      
    ) dbt_internal_test