{% macro kategorija_trajanja(kolona_trajanja) %}
    case
        when cast({{ kolona_trajanja }} as double) <= 30 then 'Kratka'
        when cast({{ kolona_trajanja }} as double) <= 60 then 'Srednja'
        else 'Duga'
    end
{% endmacro %}
