
  
    

  create  table "analytics"."dev_assignment"."mart_film_performance__dbt_tmp"
  
  
    as
  
  (
    

with revenue as (
    select
        film_id,
        sum(amount) as total_revenue
    from "analytics"."dev_assignment"."fact_payments"
    group by 1
)

select
    f.film_id,
    f.title,
    f.category,
    f.rental_rate,
    f.inventory_count,
    f.times_rented,
    coalesce(r.total_revenue, 0.0) as total_revenue
from "analytics"."dev_assignment"."dim_films" f
left join revenue r on f.film_id = r.film_id
  );
  