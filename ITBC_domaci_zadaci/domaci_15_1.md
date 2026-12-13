#1
from pyspark.sql import functions as F
df = spark.table("workspace.refined.dostave")
zone = spark.table("workspace.refined.zone_dostave")
orders = spark.table("samples.tpch.orders")


top_10_orders = (
    orders
    .select("o_orderkey", "o_totalprice")
    .orderBy(F.col("o_totalprice").desc())
    .limit(10)
)

top_10_orders.show()

top_10_orders.explain(True)


#pitanja
1. Da li Spark mora da sortira celu tabelu da bi pronašao 10
najskupljih porudžbina? 
- Ne mora zbog kobinacije orderBy i limit 
2. Da li se u planu pojavljuje Exchange?
- pojavljuje se - PhotonShuffleExchangeSink SinglePartition 
3. Koju ulogu ima limit(10)?
- omogucava da spark optimizator prepozna obrazac i da se smanji kolicina podataka za prenos
4. Koliko je vremena potrebno za izvršavanje upita?
- 581 ms 

#2
odabrane = orders.select("o_orderkey").limit(100)
join_bez_broadcast = orders.join(odabrane, on="o_orderkey", how="inner")
join_bez_broadcast.explain(True)

join_sa_broadcast = orders.join(F.broadcast(odabrane), on="o_orderkey", how="inner")
join_sa_broadcast.explain(True)

#pitanja

1. Šta predstavlja broadcast join?
- spajanje tabela, obrajduju se podaci manjeg dataset-a i salju se na executore  veceg dataset-a
2. Koji deo podataka se šalje drugim izvršnim jedinicama
(executorima)?
- salje se manji dataframe, odabrane 
3. Da li se planovi dva upita razlikuju?
- 
4. Zašto je broadcast join pogodan kada jedna strana spajanja ima mali broj redova?
- manji skup podataka lakse staje u memoriju  executora i ne izaziva shuffle 

#3
status_summary = (
    orders
    .groupBy("o_orderstatus")
    .agg(
        F.sum("o_totalprice").alias("ukupan_iznos"),
        F.avg("o_totalprice").alias("prosecan_iznos"),
        F.count("*").alias("broj_porudzbina")
    )
    .orderBy(F.col("ukupan_iznos").desc())
)
status_summary.show()
status_summary.explain(True)

1. Zašto je za groupBy() potrebno grupisati podatke prema
istom ključu? 
- zato sto se zapisi sa istim kljucem mogu naci na razlicitim particijama i executorima
2. Šta predstavlja shuffle?
- Shuffle, Spark premešta podatke između executora, preko mreže;
3. Koju ulogu ima AQE?
- dinamički optimizuje plan izvršavanja upita tokom samog izvršavanja
4. Šta znači AdaptiveSparkPlan? 
- daptiveSparkPlan isFinalPlan=false - to je cvor koji oznacava da spark koristi AQE
5. Da li Spark može tokom izvršavanja da promijeni prvobitno planirane operacije?
- samo ukoliko je AQE  aktivan

#4
dostave_preko_100 = (
    df
    .filter(F.col("delivery_fee") > 100)
    .select("delivery_id", "courier_id", "payment_type", "delivery_fee")
)

tabela_naziv = "workspace.refined.dostave_preko_100_part"
dostave_preko_100.write \
    .mode("overwrite") \
    .partitionBy("payment_type") \
    .saveAsTable(tabela_naziv)

nova_tabela = spark.table(tabela_naziv)
nova_tabela.printSchema()
nova_tabela.show(10)

display(spark.sql(f"describe detail {tabela_naziv}"))

1. Šta znači particionisanje tabele?
- optimizacija nad Delta tabelom spaja sitne fajlove u veće
2. Prema kojoj koloni su podaci podijeljeni?
- prema koloni payment_type
3. Šta predstavlja numFiles u rezultatu DESCRIBE DETAIL?
- ukupan borj data fajlova koji ternutno pripadaju delta tabeli 
4. Zašto particionisanje može ubrzati čitanje podataka kada se često filtrira po koloni payment_type?
- umesto da cita celu tabelu i sve fajlove preskace one particije koje ne ogovaraju uslovu filtera
5. Da li particionisanje uvijek poboljšava performanse?
- ne ako imamo mnogo unique vrednosti 

#5
df_analiza = (
    df
    .filter(F.col("delivery_fee").isNotNull() & (F.col("delivery_fee") > 0))
    .withColumn("fee_po_km", F.col("delivery_fee") / F.when(F.col("delivery_distance") > 0, F.col("delivery_distance")))
    .groupBy("payment_type")
    .agg(
        F.count("*").alias("broj_dostava"),
        F.sum("delivery_fee").alias("ukupna_naknada"),
        F.avg("fee_po_km").alias("prosecna_naknada_po_km")
    )
    .orderBy(F.col("ukupna_naknada").desc())
    .limit(5)
)

df_analiza.show()

df_analiza.explain(True)