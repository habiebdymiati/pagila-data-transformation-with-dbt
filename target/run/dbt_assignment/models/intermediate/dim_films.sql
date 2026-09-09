
  
    

  create  table "analytics"."dev_assignment"."dim_films__dbt_tmp"
  
  
    as
  
  (
    

with base_films as (
    select * from "analytics"."dev_assignment"."stg_films"
),

film_categories as (
    select
        fc.film_id,
        string_agg(c.name, ', ') as category
    from "analytics"."public"."film_category" fc
    join "analytics"."public"."category" c on fc.category_id = c.category_id
    group by 1
),

inventory_stats as (
    select
        film_id,
        count(inventory_id) as inventory_count
    from "analytics"."dev_assignment"."stg_inventory"
    group by 1
),

rental_stats as (
    select
        i.film_id,
        count(r.rental_id) as times_rented
    from "analytics"."dev_assignment"."stg_rentals" r
    join "analytics"."dev_assignment"."stg_inventory" i on r.inventory_id = i.inventory_id
    group by 1
),

rating_desc as (
    select * from "analytics"."dev_assignment"."rating_descriptions"
)

select
    f.film_id,
    f.title,
    coalesce(cat.category, 'Uncategorized') as category,
    f.rating,
    rd.description as rating_description,
    f.rental_rate,
    coalesce(inv.inventory_count, 0) as inventory_count,
    coalesce(rent.times_rented, 0) as times_rented,
    case when coalesce(inv.inventory_count, 0) > 0 then true else false end as is_available
from base_films f
left join film_categories cat on f.film_id = cat.film_id
left join rating_desc rd on f.rating = rd.rating
left join inventory_stats inv on f.film_id = inv.film_id
left join rental_stats rent on f.film_id = rent.film_id
  );
  