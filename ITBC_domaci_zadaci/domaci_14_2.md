#1
from pyspark.sql import functions as F
df = spark.table("workspace.silver.dostave")

df = df.withColumn("trajanje_min", F.round((F.unix_timestamp("dropoff_datetime") - F.unix_timestamp("pickup_datetime")))/60) #transformacija

df = df.groupBy("courier_id").agg(F.sum("trajanje_min").alias("trajanje_min")) #transformacija

df = df.filter(df["trajanje_min"] > 10) #transformacija 

display(df) #akcija

#2

CREATE SCHEMA IF NOT EXISTS workspace.summary
    COMMENT 'Kreirana sema summary';

--uradio sam upload tabele iz foldera doamci 14.2

SELECT * FROM workspace.summary.2015_summary; --proverio sam da li su podaci uvezeni dobro

from pyspark.sql import functions as F
df = spark.table("workspace.summary.2015_summary")

#b.1
df.filter(df.ORIGIN_COUNTRY_NAME == 'United States').groupBy('DEST_COUNTRY_NAME').count().orderBy(F.desc('count')).display()

#b.2
spark.sql("SELECT * FROM workspace.summary.2015_summary WHERE ORIGIN_COUNTRY_NAME = 'United States' AND count < 10").show()

#b.3

df.groupBy('ORIGIN_COUNTRY_NAME').count().orderBy(F.desc('count')).display()