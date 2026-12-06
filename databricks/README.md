#Plan Medallion arhitekture — BrzaKorpa

##Bronze sloj (workspace.bronze)
Izvorni podaci. Dnevni CSV fajlovi sa podacima o dostavama iz volumena sirovi_fajlovi/dnevno/, plus pomoćni fajlovi- kurirske_sluzbe.json i zone_dostave.json i zone_dostave_dodatak.csv. Podaci se učitavaju onakvi kakvi jesu — bez čišćenja, konverzije tipova ili odbacivanja redova — i upisuju se samo dodavanjem , pa Bronze uvek čuva dokaz o originalnom stanju.

Dodatne kolone pri učitavanju:
izvorni_fajl — iz metapodataka fajla (_metadata.file_name); obezbeđuje sled svakog reda do izvornog fajla i omogućava ponovno učitavanje ili brisanje tačno određenog opsega 
ucitano_u — current_timestamp(); vreme kada je red učitan za reviziju

##Silver sloj (workspace.silver)
Pravila čišćenja i transformacije:
Deduplikacija — svaka dostava se vodi po jedinstvenom ključu delivery_id; duplikati se uklanjaju, a inkrementalno učitavanje se radi kroz MERGE po delivery_id - ažuriranje postojećih + ubacivanje novih, pa je proces idempotentan i podnosi kasno pristigle ili ispravljene podatk

Konverzija tipova —Broze sve kolone drži kao tekst, pa se u Silveru vrše pretvaranja: delivery_fee iz decimalnog zapisa sa zarezom , delivery_distance u broj, datumi preuzimanja i dostave u TIMESTAMP
Poslovna validacija — zadržavaju se samo redovi gde je broj paketa 0 ili NULL , delivery_fee nenegativan, udaljenost strogo veća od 0 i najviše 100 km, vreme dostave posle vremena preuzimanja
Izvedena kolona — trajanje_min = razlika između vremena dostave i preuzimanja u minutima
Obogaćivanje — region/grad i zona se povezuju preko dropoff_location_id = zone_dostave.location_id; naziv kurira preko courier_id


Gold sloj (workspace.gold) — dve predložene tabele
Tabela 1- gold.dostave_po_gradu_danu
Sadržaj- dan, grad , broj dostava, ukupna i prosečna vrednost narudžbina, prosečno trajanje dostave, procenat dostava dužih od obećanih 45 minuta
Poslovno pitanje- „U kojim gradovima i kojim danima BrzaKorpa ostvaruje najveći obim i vrednost dostava — i gde treba ojačati kapacitet kurira?"
Granularnost- jedan red = jedan dan u jednom gradu. Grad je prirodna tržišna jedinica, a dan jedinica planiranja kapaciteta. Ova granularnost dozvoljava agregaciju naviše bez gubitka informacija, i omogućava spajanje sa bilo kojom tabelom koja ima ključ -grad i dan (npr. vremenski podaci, cene po gradu). Ne dozvoljava raščlanjivanje na pojedinačnu dostavu

Tabela 2- gold.dostave_po_kuriru_danu
Sadržaj- dan, kurir -id + naziv, broj dostava, prosečno i najduže trajanje, prosečna kilometraža, procenat dostava preko obećanog vremena
Poslovno pitanje: „Da li svaki kurir ispunjava obećanih 45 minuta, kako se njegova brzina menja kroz nedelju i koliko je koji kurir opterećen?"
Granularnost- jedan red = jedan kurir u jednom danu. To je najmanja granica na kojoj se kuriri mogu pravedno porede . Dozvoljava agregaciju po kuriru i po danu , spaja se sa kurirske_sluzbe po courier_id i sa Tabelom 1 po danu; pojedinačne dostave se iz nje ne mogu rekonstruisati.



