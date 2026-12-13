from pyspark.sql import functions as F
from pyspark.sql.types import BooleanType
df = spark.table("workspace.refined.dostave")
zone = spark.table("workspace.refined.zone_dostave")
from pyspark.sql import functions as F
dostave = spark.table("workspace.refined.dostave")
zone = spark.table("workspace.refined.zone_dostave")
dostave.collect()
spojeno = dostave.join(
    zone,
    dostave.pickup_location_id == zone.location_id
)
spojeno.show()
filtrirano = spojeno.filter(
    (F.col("delivery_fee") +
     F.col("handling_fee") +
     F.col("extra_fee")) > 500
)
rezultat = filtrirano.groupBy("region").agg(
    F.count("*").alias("broj_dostava"),
    F.avg(
        F.col("delivery_fee") +
        F.col("handling_fee") +
        F.col("extra_fee")
    ).alias("prosecna_naknada"),
    F.max(
        F.col("delivery_fee") +
        F.col("handling_fee") +
        F.col("extra_fee")
    ).alias("najveca_naknada")
)
rezultat.orderBy(
    F.col("prosecna_naknada").desc()
).show()

dostave = spark.table("workspace.refined.dostave")
zone = spark.table("workspace.refined.zone_dostave")
ukupna_naknada_expr = (
    F.coalesce(F.col("delivery_fee").cast("double"), F.lit(0.0))
    + F.coalesce(F.col("handling_fee").cast("double"), F.lit(0.0))
    + F.coalesce(F.col("extra_fee").cast("double"), F.lit(0.0))
)

filtrirane_dostave = (
    dostave.withColumn("ukupna_naknada", ukupna_naknada_expr)
    .filter(F.col("ukupna_naknada") > 500)
    .select("pickup_location_id", "ukupna_naknada")
)
spojeno = filtrirane_dostave.join(
    F.broadcast(zone.select("location_id", "region")),
    filtrirane_dostave["pickup_location_id"] == zone["location_id"],
    how="inner",
)
rezultat = (
    spojeno.groupBy("region")
    .agg(
        F.count("*").alias("broj_dostava"),
        F.avg("ukupna_naknada").alias("prosecna_ukupna_naknada"),
        F.max("ukupna_naknada").alias("najveca_ukupna_naknada"),
    )
    .orderBy(F.col("prosecna_ukupna_naknada").desc())
)
rezultat.show(truncate=False)
rezultat.explain(True)
--shuffle mogu izazvati operacije groupBy("region")` i agregacije (`count`, `avg`, `max`), i join ako se ne korisit spajanje po kljucevima

#2

spoj = df.join(
    zone,
    df.dropoff_location_id == zone.location_id
)
print("Ukupan broj dostava:", spoj.count())
skupе = spoj.filter(
    F.col("delivery_fee") +
    F.col("handling_fee") +
    F.col("extra_fee") > 800
)
print("Broj skupih dostava:", skupе.count())
for red in skupе.collect():
    print(
        red["region"],
        red["delivery_id"],
        red["delivery_fee"]
    )

-- Glavni problem je koriscenje collect() povlaci sve podatke na driver,
visestruki poziv akcija count()  i show() jer pokrecu job-ove i racunaju iste transformacije 
sabiranje celih tabela df i zone pre filtritanja bez broacast-a


from pyspark.sql import functions as F

ukupna_cena = (
    F.coalesce(F.col("delivery_fee").cast("double"), F.lit(0.0))
    + F.coalesce(F.col("handling_fee").cast("double"), F.lit(0.0))
    + F.coalesce(F.col("extra_fee").cast("double"), F.lit(0.0))
)

rezultat_po_regionima = (
    df.withColumn("ukupna_cena", ukupna_cena)
    .filter(F.col("ukupna_cena") > 800)
    .join(
        F.broadcast(zone.select("location_id", "region")),
        df["dropoff_location_id"] == zone["location_id"],
        how="inner",
    )
    .groupBy("region")
    .agg(F.count("*").alias("broj_skupih_dostava"))
    .orderBy(F.col("broj_skupih_dostava").desc())
)

rezultat_po_regionima.show(truncate=False)
rezultat_po_regionima.explain()

explain ne izvrsava upit samo ispisuje plan izvrsavanja bez pokretanja spark job-a

#3
ukupna_cena = (
    F.coalesce(F.col("delivery_fee").cast("double"), F.lit(0.0))
    + F.coalesce(F.col("handling_fee").cast("double"), F.lit(0.0))
    + F.coalesce(F.col("extra_fee").cast("double"), F.lit(0.0))
)
rezultat_po_regionima = (
    df.withColumn("ukupna_cena", ukupna_cena)
    .filter(F.col("ukupna_cena") > 800)
    .join(
        F.broadcast(zone.select("location_id", "region")),
        df["dropoff_location_id"] == zone["location_id"],
        how="inner",
    )
    .groupBy("region")
    .agg(F.count("*").alias("broj_skupih_dostava"))
    .orderBy(F.col("broj_skupih_dostava").desc())
)
rezultat_po_regionima.show(truncate=False)
rezultat_po_regionima.explain()

dostave_bg_ns = (
    df.join(
        F.broadcast(zone.select("location_id", "region")),
        df["dropoff_location_id"] == zone["location_id"],
        how="inner",
    )
    .filter(F.col("region").isin("Beograd", "Novi Sad"))
    .withColumn("delivery_fee_num", F.col("delivery_fee").cast("double"))
)

dostave_bg_ns.cache()

izvestaj_broj = dostave_bg_ns.groupBy("region").agg(
    F.count("*").alias("broj_dostava")
)
izvestaj_naknade = dostave_bg_ns.groupBy("region").agg(
    F.avg("delivery_fee_num").alias("prosecni_delivery_fee"),
    F.max("delivery_fee_num").alias("maksimalni_delivery_fee"),
)

izvestaj_broj.show(truncate=False)
izvestaj_naknade.show(truncate=False)

izvestaj_broj.show(truncate=False)
izvestaj_naknade.show(truncate=False)

dostave_bg_ns.unpersist()

1. Zašto je korisno koristiti cache() kada isti DataFrame
koristimo više puta?
- sprecava ponovno izracunavanje transfiormacija 
2. Da li se podaci računaju i čuvaju u kešu odmah nakon poziva
cache()?
- pamti rezultat i sledeći put čitaj odatle
3. Zašto je važno pozvati unpersist() kada nam keširani podaci
više nisu potrebni? 
- oslobađa memoriju; keš ne treba držati posle upotrebe, oslobodimo memoriju za druge
