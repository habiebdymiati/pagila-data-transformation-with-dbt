{% snapshot snap_customers %}

{{
    config(
      target_schema='dev_assignment',
      unique_key='customer_id',
      strategy='check',
      check_cols=['customer_name'],
    )
}}

select 
    customer_id,
    first_name || ' ' || last_name as customer_name
from {{ ref('stg_customers') }}

{% endsnapshot %}
