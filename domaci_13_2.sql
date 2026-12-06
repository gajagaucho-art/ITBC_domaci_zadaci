-- 1. 
--krirati schemu backup
CREATE SCHEMA IF NOT EXISTS workspace.backup
  COMMENT 'Kreirana shema backup';

  -- kreirati volume izvestaji
CREATE VOLUME IF NOT EXISTS workspace.raw.izvestaji
  COMMENT 'Kreiran volume izvestaji';
-- islistati tabele iz svih 3 sheme raw,refined i modeled
SHOW TABLES IN workspace.raw;
SHOW TABLES IN workspace.refined;
SHOW TABLES IN workspace.modeled;

-- Za svaku tabelu iz šeme refined prikažite: broj redova; broj kolona; nazive i tipove kolona.

DESCRIBE EXTENDED workspace.refined.dostave;
SELECT COUNT(*) FROM workspace.refined.dostave;
DESCRIBE EXTENDED workspace.refined.kurirske_sluzbe;
SELECT COUNT(*) FROM workspace.refined.kurirske_sluzbe;
DESCRIBE EXTENDED workspace.refined.zone_dostave;
SELECT COUNT(*) FROM  workspace.refined.zone_dostave;


--2. 
SELECT * FROM workspace.raw.dostave;

SELECT COUNT(*) FROM workspace.raw.dostave WHERE delivery_fee IS NULL;  --OR delivery_fee ='0.00'; -- sve dostave imaju vrednost , ali ako je  vrednost 0 onda nas upit vraca 7590
SELECT MIN(handling_fee), MAX(handling_fee), ROUND(AVG(handling_fee),2) FROM workspace.raw.dostave; -- min je 0, max je 99.99 prosek je 33.19
SELECT MIN(extra_fee), MAX(extra_fee), ROUND(AVG(extra_fee),2) FROM workspace.raw.dostave; --min je 0 max je 270 prosek je 14.76
SELECT MIN(order_value), MAX(order_value), ROUND(AVG(order_value),2) FROM workspace.raw.dostave; --min ke 1000.08, max je 9999.84, prosek je 4834.54
SELECT * FROM workspace.raw.dostave WHERE package_count IS NULL; --imamo 1731 red de je  package_count null
SELECT * FROM workspace.raw.dostave WHERE payment_type NOT IN ('cash', 'card'); -- podaci su sredjeni i koliko vidim nema neocekivanih vrednosti
