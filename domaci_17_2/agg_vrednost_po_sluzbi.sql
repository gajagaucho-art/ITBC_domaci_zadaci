{% set zone_keys = ['zona_1', 'zona_2', 'zona_3'] %}

select
    d.naziv as naziv_kurirske_sluzbe,
    count(*) as ukupan_broj_dostava,
    round(sum(cast(f.delivery_fee as double)), 2) as ukupan_iznos_naplacen
    {% for z in zone_keys %},
    count(case when f.dropoff_zona_key = '{{ z }}' then 1 end) as {{ z }}
    {% endfor %}
from {{ ref('fact_dostave') }} as f
left join {{ ref('dim_kurirska_sluzba') }} as d
    on f.sluzba_key = d.sluzba_key
group by
    d.naziv