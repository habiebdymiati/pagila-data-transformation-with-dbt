
  create view "analytics"."dev_assignment"."stg_films__dbt_tmp"
    
    
  as (
    

select
    film_id,
    title,
    description,
    rental_rate,
    replacement_cost,
    length as length_minutes,
    rating::text as rating  -- Pagila stores this as an enum; cast to text
from "analytics"."public"."film"
  );