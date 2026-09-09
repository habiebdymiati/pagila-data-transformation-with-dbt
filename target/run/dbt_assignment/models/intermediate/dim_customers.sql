
  
    

  create  table "analytics"."dev_assignment"."dim_customers__dbt_tmp"
  
  
    as
  
  (
    

with customers as (
    select 
        customer_id,
        first_name || ' ' || last_name as customer_name --macro
    from "analytics"."dev_assignment"."stg_customers"
),

rental_stats as (
    select
        customer_id,
        count(rental_id) as total_rentals,
        min(rented_at) as first_rented_at,
        max(rented_at) as last_rented_at
    from "analytics"."dev_assignment"."stg_rentals"
    group by 1
),

payment_stats as (
    select
        customer_id,
        sum(amount) as lifetime_payment_total
    from "analytics"."dev_assignment"."stg_payments"
    group by 1
)

select
    c.customer_id,
    c.customer_name,
    coalesce(r.total_rentals, 0) as total_rentals,
    r.first_rented_at,
    r.last_rented_at,
    coalesce(p.lifetime_payment_total, 0.0) as lifetime_payment_total
from customers c
left join rental_stats r on c.customer_id = r.customer_id
left join payment_stats p on c.customer_id = p.customer_id
  );
  