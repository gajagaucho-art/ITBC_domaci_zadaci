{{ config(materialized = 'view') }}

with base as (
    select
        payment_type,
        cast(order_value as double) as order_value
    from {{ ref('fact_dostave') }}
),

agg as (
    select
        payment_type,
        count(*) as broj_dostava,
        round(sum(order_value), 2) as ukupna_vrednost,
        round(avg(order_value), 2) as prosecna_vrednost_dostave
    from base
    group by payment_type
)

select
    payment_type,
    broj_dostava,
    ukupna_vrednost,
    prosecna_vrednost_dostave,
    round(
        100.0 * broj_dostava / nullif(sum(broj_dostava) over (), 0),
        2
    ) as procenat_u_ukupnom_broju
from agg
