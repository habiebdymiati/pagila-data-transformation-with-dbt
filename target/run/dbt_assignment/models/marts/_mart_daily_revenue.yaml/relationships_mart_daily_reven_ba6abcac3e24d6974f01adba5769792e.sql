
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select paid_date as from_field
    from "analytics"."dev_assignment"."mart_daily_revenue"
    where paid_date is not null
),

parent as (
    select paid_date as to_field
    from "analytics"."dev_assignment"."fact_payments"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test