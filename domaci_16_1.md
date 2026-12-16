#1
from pyspark.sql import functions as F
df = spark.table("workspace.refined.dostave")
zone = spark.table("workspace.refined.zone_dostave")

from pyspark.sql import functions as F
skupe_dostave = df.filter(F.col("delivery_fee") > 300)
skupe_dostave.createOrReplaceTempView("skupe_dostave_v")

%sql
SELECT
  payment_type,
  COUNT(*) AS broj_dostava,
  AVG(delivery_fee) AS prosecna_delivery_fee
FROM skupe_dostave_v
GROUP BY payment_type
ORDER BY broj_dostava DESC
LIMIT 10;

upit = """
SELECT
  payment_type,
  COUNT(*) AS broj_dostava,
  AVG(delivery_fee) AS prosecna_delivery_fee
FROM skupe_dostave_v
GROUP BY payment_type
"""
rezultat = (
    spark.sql(upit)
    .orderBy(F.col("broj_dostava").desc())
    .limit(10)
)
display(rezultat)

#2
def kategorija_naknade(naknada):
    if naknada is None:
        return None
    elif naknada <= 100:
        return "niska"
    elif naknada <= 500:
        return "srednja"
    else:
        return "visoka"
from pyspark.sql.types import StringType
naknada_udf = F.udf(kategorija_naknade, StringType())

python_rez = (
    df.withColumn("kategorija", naknada_udf(F.col("delivery_fee")))
    .groupBy("kategorija")
    .count()
    .orderBy("kategorija")
)
display(python_rez)
spark.udf.register("kategorija_naknade", kategorija_naknade, StringType())
df.createOrReplaceTempView("sve_dostave_v")

%sql
SELECT
  kategorija_naknade(delivery_fee) AS kategorija,
  COUNT(*) AS count
FROM sve_dostave_v
GROUP BY kategorija_naknade(delivery_fee)
ORDER BY kategorija;

#3
def broj_particija(data):
  return data.select(F.spark_partition_id()).distinct().count()

po_regionu = df.join(
    zone, F.col("pickup_location_id") == F.col("location_id"), how="inner"
).groupBy("region").count()
print("Početni broj particija:", broj_particija(po_regionu))

po_regionu_6 = po_regionu.repartition(6)
print("Broj particija nakon repartition(6):", broj_particija(po_regionu_6))

po_regionu_2 = po_regionu_6.coalesce(2)
print("Broj particija nakon coalesce(2):", broj_particija(po_regionu_2))

po_regionu_8 = po_regionu_2.coalesce(8)
print("Broj particija nakon coalesce(8):", broj_particija(po_regionu_8))
# dobijamo 6 particija , zato sto ako smo na pocetku stavili nas broj particija na 6 pa nakon toga smanjili na 2, ao opet hocemo da podignemo broj particija mozemo to da uradimo ali ce maksimalan broj particija biti 6, mogli smo da dobijemo npr. 6,5,4,3 ali vece od 6 ne moze

# repartition(n): uzme sve redove iponovo ih rasporediun novih particija. Redovi putuju između mašina, to je shuffle: sporo, ali particije ispadnu ujednačene. Broj može da ide i gore i dole. a coalesce(n): ne pomera redove. Samo spoji postojeće susedne particije u manje, veće particije. Nema shuffle-a, paje brzo, ali particije mogu ispasti neujednačene. Broj može samo da ide dole.
# ne moze , ako se prosledite broj veći od trenutnog broja particija


# 4. 1-Što je cilj veći, MERGE je sporiji, i imamo UPDATE SET i INSERT a to azurira sve cak i ako su vrednosti iste.
# 2- dodao bih ON t.delivery_id = s.delivery_id
#   AND t.pickup_datetime BETWEEN '2024-01-08 00:00:00' AND '2024-01-08 23:59:59'