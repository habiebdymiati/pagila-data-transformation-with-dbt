
  
    

  create  table "analytics"."dev_assignment"."fact_payments__dbt_tmp"
  
  
    as
  
  (
    

select
    p.payment_id,
    p.paid_at,
    p.paid_at::date as paid_date,
    p.customer_id,
    c.first_name || ' ' || c.last_name as customer_name,
    p.staff_id,
    i.store_id,
    p.rental_id,
    i.film_id,
    f.title as film_title,
    p.amount
from "analytics"."dev_assignment"."stg_payments" p
join "analytics"."dev_assignment"."stg_customers" c on p.customer_id = c.customer_id
left join "analytics"."dev_assignment"."stg_rentals" r on p.rental_id = r.rental_id
left join "analytics"."dev_assignment"."stg_inventory" i on r.inventory_id = i.inventory_id
left join "analytics"."dev_assignment"."stg_films" f on i.film_id = f.film_id
  );
  