{{
  config(
    materialized = 'incremental',
    unique_key = ['mesec_key', 'zona_key'],
    incremental_strategy = 'merge'
  )
}}

with src as (
    select
        date_format(cast(datum_key as date), 'yyyy-MM') as mesec_key,
        dropoff_zona_key as zona_key,
        cast(delivery_distance as double) as delivery_distance
    from {{ ref('fact_dostave') }}
    where datum_key is not null
      and dropoff_zona_key is not null

    {% if is_incremental() %}
      and date_format(cast(datum_key as date), 'yyyy-MM') >= (
          select coalesce(max(mesec_key), '1900-01') from {{ this }}
      )
    {% endif %}
)

select
    mesec_key,
    zona_key,
    count(*) as broj_dostava,
    round(sum(delivery_distance), 2) as ukupna_udaljenost_km,
    round(avg(delivery_distance), 2) as prosecna_udaljenost_km
from src
group by
    mesec_key,
    zona_key
