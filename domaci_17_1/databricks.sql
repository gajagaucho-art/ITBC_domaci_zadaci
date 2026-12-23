--pokrenuto u databricks


SELECT datum_key, count(*) AS redova, sum(broj_dostava) AS dostava
FROM IDENTIFIER('workspace.' || schema_name || '.fact_dnevne_dostave_po_sluzbi')
GROUP BY datum_key ORDER BY datum_key;


INSERT INTO IDENTIFIER('workspace.' || schema_name || '.raw_dostave')
SELECT *, _metadata.file_name AS izvorni_fajl, current_timestamp() AS ucitano_u
FROM read_files('/Volumes/workspace/' || schema_name || '/sirovi_fajlovi/dnevno/dostave_2024-01-03.csv',
  format => 'csv', header => true, inferColumnTypes => false);

  SELECT (SELECT sum(broj_dostava) FROM IDENTIFIER('workspace.' || schema_name || '.fact_dnevne_dostave_po_sluzbi')) AS u_incremental,
 (SELECT count(*) FROM IDENTIFIER('workspace.' || schema_name || '.fact_dostave')) AS u_fact_dostave;


--pokrenuto i zaista je VIEW
DESCRIBE TABLE EXTENDED IDENTIFIER('workspace.' || schema_name || '.agg_kasnjenje_po_regionu');


/* pitanja i odgovori:
-Kojim redom je dbt pokrenuo modele u koraku 4A2? Zašto baš tim?
refined_ → fact_dostave → fact_dnevne_dostave_po_sluzbi
-Šta je drugačije u Detailsza fact_dnevne_dostave_po_sluzbi u prvom i drugomrun-u?
prvi run pravi tabelu bez whre iz is_incremental();
drugi run ubacuje inkrementalni where i ponaša se kao merge
*/