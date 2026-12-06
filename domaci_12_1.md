--1
select round(sum(ucitano_u) / 1024 / 1024 / 1024, 2) as velicina

from dostave;

--2

select count(*)
from information_schema.tables
where table_schema = 'source';
select count(*)
from information_schema.columns
where table_schema = 'source' and data_type = 'date';


--3
select column_name, data_type
from information_schema.columns
where table_schema = 'source' and table_name = 'dostave';

#4

 
spark.sql("DROP TABLE IF EXISTS workspace.source.ocene_kupaca_2")
spark.sql("CREATE TABLE workspace.source.ocene_kupaca_2 AS SELECT *, _metadata.file_name, _metadata.file_size FROM workspace.source.ocene_kupaca")

#5

tb = 5
gb = tb * 1024  # 5120 GB
print(f"Količina podataka: {tb} tb = {gb} gb")

cenovnik = spark.sql(f"""
  select
    sku_name,
    pricing.`default` as `cena_po_gb_mesečno_usd`,
    {gb} AS gb_za_skaldistenje,
    round({gb} * pricing.`default`, 2) as `mesečni_trošak_usd`
  from system.billing.list_prices
  where sku_name LIKE '%STORAGE%'
    and price_end_time is null
    and currency_code = 'USD'
""")
display(cenovnik)