{{
  config(
    materialized = 'incremental',
    unique_key = ['datum_key', 'payment_type'],
    incremental_strategy = 'merge'
  )
}}

with filtered as (
    select
        cast(datum_key as date) as datum_key,
        payment_type,
        cast(order_value as double) as order_value
    from {{ ref('fact_dostave') }}
    where datum_key is not null
      and payment_type is not null

    {% if is_incremental() %}
      and cast(datum_key as date) >= (
          select date_sub(coalesce(max(datum_key), current_date()), 2)
          from {{ this }}
      )
    {% endif %}
)

select
    datum_key,
    payment_type,
    count(*) as broj_dostava,
    round(sum(order_value), 2) as ukupna_vrednost,
    round(avg(order_value), 2) as prosecna_vrednost
from filtered
group by
    datum_key,
    payment_type
