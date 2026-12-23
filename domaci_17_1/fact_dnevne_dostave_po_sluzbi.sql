{{ config(materialized='incremental', unique_key=['datum_key', 'sluzba_key']) }}

SELECT datum_key, sluzba_key,
       count(*) AS broj_dostava,
       sum(kasni) AS broj_kasnih,
       round(sum(order_value), 2) AS ukupna_vrednost,
       round(avg(trajanje_min) / 60, 1) AS prosek_trajanja_h
FROM {{ ref('fact_dostave') }}

{% if is_incremental() %}
WHERE datum_key >= (SELECT max(datum_key) FROM {{ this }})
{% endif %}

GROUP BY datum_key, sluzba_key

