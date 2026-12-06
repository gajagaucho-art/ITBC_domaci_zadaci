--1
select courier_id, concat('Najviše dostava ima služba ', courier_id, ': ', count(*)) as broj_dostava
from dostave
group by courier_id
order by broj_dostava desc
limit 1


--2
select ocena, concat('Ocena ',ocena, ': ', count(*), ' (', round(count(*) * 100.0 / sum(count(*)) over(), 2), '%)') as broj_ocena
from ocene_kupaca
group by ocena
order by ocena;

--3
select count(distinct courier_id) as broj_kurira, round(count(*) / count(distinct courier_id), 2) as prosecan_broj_dostava
from dostave;

--4
select payment_type, concat('Najčešći način plaćanja je ', payment_type, ' sa ', count(*), ' dostava.') as  broj_placanja
from dostave
group by payment_type
order by broj_placanja desc
limit 1;

#5 optimizacija 


spark.sql("OPTIMIZE workspace.source.ocene_kupaca")
spark.sql("OPTIMIZE workspace.source.ocene_kupaca_2")
spark.sql("OPTIMIZE workspace.source.dostave")
spark.sql("OPTIMIZE workspace.source.kurirske_sluzbe")
spark.sql("OPTIMIZE workspace.source.kurirske_sluzbe_v2")
spark.sql("OPTIMIZE workspace.source.vreme")
spark.sql("OPTIMIZE workspace.source.zone_dostave")
spark.sql("OPTIMIZE workspace.source.zone_dostave_v2")

