%sql
--select count(*) from workspace.source.dostave;

select 
count(*) as br_dostava,
z.region
from workspace.source.dostave as d 
join workspace.source.zone_dostave_v2 as z on d.dropoff_location_id = z.location_id
group by z.region


# spark.sql i toPandas
spark.sql('''select count(*) as br_dostava,z.region 
                from workspace.source.dostave as d 
                    join workspace.source.zone_dostave_v2 as z 
                    on d.dropoff_location_id = z.location_id 
                    group by z.region''').toPandas()


# Imamo 5 redova jer grupisemo po gradovima 

