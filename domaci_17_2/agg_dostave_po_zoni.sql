{% set samo_skupi_paketi = false %}

select
    dropoff_zona_key as zona_key,
    count(*) as broj_dostava,
    round(avg(cast(order_value as double)), 2) as prosecna_vrednost_dostave,
    round(avg(cast(trajanje_min as double)), 2) as prosecno_trajanje_min
from {{ ref('fact_dostave') }}
{% if samo_skupi_paketi %}
where cast(order_value as double) > 1000
{% endif %}
group by
    dropoff_zona_key
