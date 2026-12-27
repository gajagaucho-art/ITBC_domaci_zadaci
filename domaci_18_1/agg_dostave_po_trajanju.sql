with filtrirane_dostave as (
    select
        {{ kategorija_trajanja('trajanje_min') }} as kategorija_trajanja,
        cast(order_value as double) as order_value
    from {{ ref('fact_dostave') }}
    where trajanje_min is not null
      and cast(order_value as double) > {{ var('minimalna_vrednost') }}
)

select
    kategorija_trajanja,
    count(*) as broj_dostava,
    round(sum(order_value), 2) as ukupna_vrednost,
    round(avg(order_value), 2) as prosecna_vrednost
from filtrirane_dostave
group by
    kategorija_trajanja
