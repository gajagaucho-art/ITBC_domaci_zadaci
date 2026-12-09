#1
from pyspark.sql import functions as F
df = spark.table("workspace.silver.dostave")

df = df.withColumn("trajanje_min", F.round((F.unix_timestamp("dropoff_datetime") - F.unix_timestamp("pickup_datetime")))/60) #transformacija

df = df.groupBy("courier_id").agg(F.sum("trajanje_min").alias("trajanje_min")) #transformacija

df = df.filter(df["trajanje_min"] > 10) #transformacija 

display(df) #akcija

#2

