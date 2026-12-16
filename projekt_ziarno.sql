--==============================ETAP 1==============================
CREATE TABLE klienci(
klient_id integer PRIMARY KEY,
imie text NOT NULL,
nazwisko text  NOT NULL,
email text NOT NULL,
miasto text,
data_rejestracji date  NOT NULL,
zrodlo_pozyskania text,
zgoda_marketingowa boolean NOT NULL DEFAULT false
);


CREATE TABLE produkty(
produkt_id integer PRIMARY KEY,
nazwa text NOT NULL, 
kategoria text NOT NULL,
cena_katalogowa numeric(10,2) NOT NULL CHECK(cena_katalogowa>=0), -- numeric because it is money and must be exact, 2 digits after the dot
aktywny boolean NOT NULL DEFAULT true
);


CREATE TABLE zamowienia(
zamowienie_id integer PRIMARY KEY,
klient_id integer NOT NULL REFERENCES klienci (klient_id),
data_zamowienia timestamp NOT NULL, -- timestamp because the data has both date and time
status text NOT NULL,
kod_rabatowy text,
kanal text NOT NULL,
koszt_dostawy numeric(10,2) NOT NULL DEFAULT 0  -- numeric because it is money and must be exact, 2 digits after the dot
);

CREATE TABLE pozycje(
pozycja_id integer PRIMARY KEY, 
zamowienie_id integer NOT NULL  REFERENCES zamowienia(zamowienie_id),
produkt_id integer NOT NULL  REFERENCES produkty(produkt_id),
ilosc integer NOT NULL  CHECK(ilosc>0),
cena numeric(10,2) NOT NULL CHECK (cena>=0)
);


CREATE TABLE zwroty(
zwrot_id integer PRIMARY KEY,
zamowienie_id integer NOT NULL REFERENCES zamowienia(zamowienie_id),
produkt_id integer NOT NULL REFERENCES produkty(produkt_id),
data_zwrotu date NOT NULL ,
powod text
);


ALTER TABLE produkty ADD COLUMN opis text;


-- Find orders of one client faster
CREATE INDEX idx_zamowienia_klient ON zamowienia(klient_id);

-- Find items of one order faster
CREATE INDEX idx_pozycje_zamowienie ON pozycje(zamowienie_id);


SELECT table_name, COUNT(*) AS kolumny
FROM information_schema.columns
WHERE table_schema = 'public'
GROUP BY table_name
ORDER BY table_name;
--==============================ETAP 2==============================

SELECT 'klienci' AS tabela, count(*) AS liczba_wierszy FROM klienci
UNION ALL 
SELECT 'pozycje', count(*) FROM pozycje
UNION ALL 
SELECT 'produkty', count(*) FROM produkty
UNION ALL 
SELECT 'zamowienia', count(*) FROM zamowienia
UNION ALL 
SELECT 'zwroty', count(*) FROM zwroty;

SELECT *
FROM produkty
LIMIT 5;

-- New product: Kawa Świąteczna
INSERT INTO produkty (produkt_id,nazwa,Kategoria,cena_katalogowa)
VALUES(52,'Kawa Świąteczna','Kawa ziarnista',49.99)


-- Two new products added in one statement
INSERT INTO produkty (produkt_id,nazwa,Kategoria,cena_katalogowa,aktywny)
VALUES 
	(53,'Herbata Zimowa','Herbata',29.99, DEFAULT),
	(54,'Herbata Testowa','Herbata',1,FALSE)

	
	
-- Price change for Kawa Świąteczna: check first, then update
SELECT *
FROM produkty
WHERE produkt_id=52;

UPDATE produkty
SET cena_katalogowa=54.99
WHERE produkt_id=52;

SELECT *
FROM produkty
WHERE produkt_id=52;
	
-- Herbata Testowa was added by mistake: check first, then delete

SELECT *
FROM produkty
WHERE produkt_id=54;

DELETE FROM produkty
WHERE produkt_id=54;

SELECT produkt_id, nazwa, cena_katalogowa
FROM produkty
WHERE produkt_id >= 50
ORDER BY produkt_id;



CREATE TABLE zamowienia_anulowane AS
SELECT *
FROM zamowienia
WHERE status='anulowane';
--==============================ETAP 3==============================
SELECT DISTINCT status
FROM zamowienia;

SELECT DISTINCT kanal
FROM zamowienia;

SELECT DISTINCT kategoria
FROM produkty;

SELECT DISTINCT powod
FROM zwroty
ORDER BY powod;

SELECT DISTINCT miasto
FROM klienci
ORDER BY miasto;


SELECT klient_id
FROM klienci
WHERE email LIKE '%@ziarno.test'


-- I am checking which discount codes exist and how the absence of
-- a discount code is stored in the data.
SELECT kod_rabatowy, COUNT(*)
FROM zamowienia
GROUP BY kod_rabatowy
ORDER BY COUNT(*) DESC

-- The empty value is stored as an empty text (''), not as NULL.
-- So I count orders with and without a code using this empty value.
SELECT
    COUNT(*) FILTER (WHERE kod_rabatowy <> '')    AS z_kodem,
    COUNT(*) FILTER (WHERE kod_rabatowy = '')     AS bez_kodu,
    COUNT(*) FILTER (WHERE kod_rabatowy = 'KAWA30') AS z_kawa30 
FROM zamowienia;


SELECT produkt_id,nazwa,cena_katalogowa
FROM produkty
ORDER BY cena_katalogowa DESC
LIMIT 10;

SELECT produkt_id,nazwa,cena_katalogowa,aktywny
FROM produkty
WHERE aktywny IS NOT true;



SELECT count(*) AS grudzien_2025
FROM zamowienia
WHERE data_zamowienia >= '2025-12-01'
AND data_zamowienia < '2026-01-01';


SELECT *
FROM zamowienia_anulowane
LIMIT 5;

SELECT count(*) AS anulowane_2025
FROM zamowienia_anulowane
WHERE data_zamowienia >='2025-01-01'
AND data_zamowienia <'2026-01-01';


SELECT DISTINCT p.produkt_id,pr.nazwa
FROM pozycje p
JOIN produkty pr ON pr.produkt_id=p.produkt_id
WHERE p.cena=0;
--==============================ETAP 4==============================


-- I am checking how the corrected city names will look.
-- I remove spaces, change the text to lower case and fix
-- "warszawa", "W-wa" and "Krakow".
SELECT DISTINCT miasto,
CASE
	WHEN LOWER(TRIM(miasto)) IN ('warszawa','w-wa') THEN 'Warszawa'
	WHEN LOWER(TRIM(miasto))='krakow' THEN 'Kraków'
	ELSE INITCAP(trim(miasto))
END AS miasto_poprawione
FROM klienci;

-- Update: apply the same correction to the table.
UPDATE klienci 
SET miasto= CASE
	WHEN LOWER(TRIM(miasto)) IN ('warszawa','w-wa') THEN 'Warszawa'
	WHEN LOWER(TRIM(miasto))='krakow' THEN 'Kraków'
	ELSE INITCAP(trim(miasto))
	END;

-- Check: only clean, unique city names should remain.
SELECT DISTINCT miasto
FROM klienci
ORDER BY 1;

SELECT nazwa, cena_katalogowa,
	CASE
		WHEN cena_katalogowa=0 THEN 'gratis'
		WHEN cena_katalogowa<50 THEN 'do 50zł'
		WHEN cena_katalogowa<=200 THEN '50-200zł'
		ELSE 'powyżej 200zł'
	END AS przedzial
FROM produkty
ORDER BY cena_katalogowa;


SELECT zamowienie_id, data_zamowienia,
	EXTRACT(YEAR FROM data_zamowienia) AS rok,
    EXTRACT(MONTH FROM data_zamowienia) AS miesiac,
	EXTRACT(ISODOW FROM data_zamowienia) AS dzien_tygodnia
FROM zamowienia
ORDER BY zamowienie_id;

SELECT klient_id,imie,nazwisko, DATE '2025-12-31'-data_rejestracji AS dni_jako_klient
from klienci
WHERE data_rejestracji IS NOT NULL;

SELECT email,
	   LOWER(email) AS email_male_litery,
	   SPLIT_PART(LOWER(email),'@',2) AS domena
FROM klienci;


-- I use ROUND to round the result to 2 decimal places (grosze).
SELECT produkt_id,nazwa,cena_katalogowa,ROUND(cena_katalogowa*0.90,2) AS cena_po_rabacie
FROM produkty;

--==============================ETAP 5==============================
SELECT status,kanal, count (*) AS zamowienia
FROM zamowienia
GROUP BY status, kanal
ORDER BY status,kanal;

SELECT miasto,count (*)
FROM klienci
GROUP BY miasto
HAVING count(*)>200;

SELECT kategoria, 
	   count(*) AS liczba_produktow,
	   ROUND(AVG(cena_katalogowa),2) AS avg,
	   MIN(cena_katalogowa) AS najniższa_cena,
	   MAX(cena_katalogowa) AS najwyższa_cena
FROM produkty
GROUP BY kategoria;

SELECT count(*) AS pozycje,
	   SUM(ilosc) AS sztuki,
	   SUM(ilosc*cena) AS wartosc
FROM pozycje; 

SELECT DATE_TRUNC('month',data_zamowienia)::date AS miesiac, 
	   count (*) AS zamowienia
FROM zamowienia
WHERE data_zamowienia >= '2025-01-01'
AND   data_zamowienia<'2026-01-01'
GROUP BY DATE_TRUNC('month', data_zamowienia)
ORDER BY miesiac;

SELECT powod, count (*) AS ilosc
FROM zwroty
GROUP BY powod
ORDER BY ilosc DESC;

SELECT count (*) AS klienci_z_ponad_10_zamowieniami
FROM(
	SELECT klient_id
	FROM zamowienia
	GROUP BY klient_id
	HAVING COUNT(*)>10
) AS aktywni;

--==============================ETAP 6==============================

SELECT 
	   EXTRACT(YEAR FROM z.data_zamowienia) 									AS rok,
	   count(DISTINCT z.zamowienie_id) 											AS zamowienia,
	   SUM(p.ilosc*p.cena) 														AS przychod,
	   ROUND(SUM(p.ilosc*p.cena)/count(DISTINCT z.zamowienie_id),2) 			AS srednia
FROM zamowienia AS z 
JOIN pozycje AS p ON p.zamowienie_id=z.zamowienie_id
JOIN klienci AS k ON k.klient_id=z.klient_id
WHERE z.status='zrealizowane' AND k.email NOT LIKE '%@ziarno.test'
GROUP BY EXTRACT(YEAR FROM z.data_zamowienia)
ORDER BY rok;


SELECT 
		pro.kategoria 			AS kategoria,
		SUM(p.ilosc*p.cena)  	AS przychod
FROM produkty AS pro
JOIN pozycje AS p ON p.produkt_id=pro.produkt_id
JOIN zamowienia z ON z.zamowienie_id=p.zamowienie_id
JOIN klienci k ON k.klient_id=z.klient_id
WHERE 
	z.status='zrealizowane' AND 
	k.email NOT like'%@ziarno.test' AND
	z.data_zamowienia >='2025-01-01' AND
	z.data_zamowienia<'2026-01-01'
GROUP BY pro.kategoria
ORDER BY przychod DESC;


SELECT k.klient_id,
	k.imie||' '||k.nazwisko AS "imie i nazwisko",
	k.miasto AS miasto,
	SUM(p.ilosc*p.cena) AS wydatki
FROM zamowienia z
JOIN pozycje AS p ON p.zamowienie_id=z.zamowienie_id
JOIN klienci AS k ON k.klient_id=z.klient_id
WHERE
	z.status='zrealizowane' AND 
	k.email NOT like'%@ziarno.test' AND
	z.data_zamowienia >='2025-01-01' AND
	z.data_zamowienia<'2026-01-01'
GROUP BY k.klient_id, k.imie, k.nazwisko, k.miasto
ORDER BY wydatki DESC
LIMIT 10;


SELECT pro.kategoria AS kategoria,
	   count(p.pozycja_id) AS ilosc,
	   count(zw.zwrot_id) AS ilosc_zwrotow,
	   ROUND(100.0 * COUNT(zw.zwrot_id) / COUNT(p.pozycja_id), 1) AS proc_zwrotow
FROM produkty AS  pro
JOIN pozycje AS p ON p.produkt_id=pro.produkt_id
JOIN zamowienia z ON z.zamowienie_id=p.zamowienie_id
JOIN klienci AS k ON k.klient_id=z.klient_id
LEFT JOIN zwroty AS zw ON zw.zamowienie_id=p.zamowienie_id AND zw.produkt_id    = p.produkt_id
WHERE z.status = 'zrealizowane'
AND k.email NOT LIKE '%@ziarno.test'
AND p.cena > 0
GROUP BY pro.kategoria
ORDER BY proc_zwrotow DESC;

SELECT zw.powod,
       COUNT(*) AS liczba_zwrotow,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS procent
FROM zwroty AS zw
JOIN produkty AS p ON p.produkt_id = zw.produkt_id
JOIN zamowienia AS z ON z.zamowienie_id = zw.zamowienie_id
JOIN klienci AS k ON k.klient_id = z.klient_id
WHERE p.kategoria = 'Ekspresy'
  AND z.status = 'zrealizowane'
  AND k.email NOT LIKE '%@ziarno.test'
GROUP BY zw.powod
ORDER BY liczba_zwrotow DESC;

SELECT p.produkt_id, p.nazwa
FROM produkty AS p
WHERE NOT exists(
	SELECT 1
	FROM pozycje AS po
	WHERE po.produkt_id=p.produkt_id
	);



SELECT SUM(ilosc * cena) AS przychod_kontrola
FROM pozycje
WHERE zamowienie_id IN (
    SELECT z.zamowienie_id
    FROM zamowienia AS z
    JOIN klienci AS k ON k.klient_id = z.klient_id
    WHERE z.status = 'zrealizowane'
      AND k.email NOT LIKE '%@ziarno.test'
);


--==============================ETAP 7==============================


SELECT produkt_id, nazwa,cena_katalogowa
FROM produkty
WHERE cena_katalogowa > (
						SELECT AVG(cena_katalogowa)
						FROM produkty
						)
ORDER BY cena_katalogowa DESC;


SELECT  
	  CASE WHEN z.kod_rabatowy='KAWA30' THEN 'KAWA30'
					  ELSE 'bez KAWA30'
					  END AS grupa,
					  COUNT(*) AS klienci,
					  COUNT(*) FILTER (WHERE(
        					SELECT COUNT(*)
        					FROM zamowienia AS z2
        					WHERE z2.klient_id = pz.klient_id
          					  AND z2.status = 'zrealizowane'
    					) > 1) AS powracajacy
FROM
(
	SELECT k.klient_id, k.imie, k.nazwisko, MIN(data_zamowienia) AS pierwsze_zamowienie
	FROM  klienci AS k
	JOIN zamowienia AS z ON z.klient_id=k.klient_id
	WHERE k.email NOT LIKE '%@ziarno.test'
	GROUP BY k.klient_id,k.imie,k.nazwisko
	HAVING MIN(z.data_zamowienia)>='2025-09-01'
		AND MIN(z.data_zamowienia)<'2025-11-01'
) AS pz
JOIN zamowienia AS z ON z.klient_id=pz.klient_id 
 AND z.data_zamowienia = pz.pierwsze_zamowienie
GROUP BY CASE WHEN z.kod_rabatowy = 'KAWA30' THEN 'KAWA30'
              ELSE 'bez KAWA30'
         END;



SELECT count(*) AS klienci
FROM klienci AS k
WHERE k.zgoda_marketingowa
	AND k.email NOT LIKE '%@ziarno.test'
	AND (
		SELECT count(*)
		FROM zamowienia AS z
		WHERE z.klient_id=k.klient_id 
			AND status='zrealizowane'
		)>=2
	AND NOT EXISTS(SELECT 1 FROM zamowienia AS z
		WHERE z.klient_id=k.klient_id
		AND z.status='zrealizowane' 
		AND z.data_zamowienia>= DATE '2025-12-31'-180
		AND z.data_zamowienia < DATE '2026-01-01'
		);

CREATE VIEW v_sprzedaz_miesieczna AS 
SELECT 
	DATE_TRUNC('month', z.data_zamowienia) AS miesiac,
	p.kategoria AS kategoria,
	SUM(po.cena*po.ilosc) AS przychod
FROM pozycje AS po 
JOIN zamowienia AS z ON z.zamowienie_id=po.zamowienie_id
JOIN produkty AS p ON p.produkt_id=po.produkt_id
JOIN klienci AS k ON k.klient_id=z.klient_id
WHERE z.status='zrealizowane'
	AND k.email NOT LIKE '%@ziarno.test'
GROUP BY 1,2;


SELECT *
FROM v_sprzedaz_miesieczna
ORDER BY miesiac, przychod DESC;

--==============================ETAP 8==============================

--number of rows
SELECT count(*)
FROM v_sprzedaz_miesieczna;


SELECT 
	(SELECT SUM(przychod) FROM v_sprzedaz_miesieczna) AS suma_z_widoku,
	(SELECT SUM(p.ilosc*p.cena)
		FROM pozycje AS p 
		JOIN zamowienia AS z ON p.zamowienie_id=z.zamowienie_id
		JOIN klienci AS k ON k.klient_id=z.klient_id
		WHERE z.status='zrealizowane' 
			AND k.email NOT LIKE '%@ziarno.test') AS suma_kontrola;


SELECT count(*) AS wiersze,count(DISTINCT zamowienie_id) AS rozne_zamowienia
FROM zamowienia;


SELECT COUNT(*) AS liczba_kont, COUNT(DISTINCT LOWER(email)) AS liczba_osob
FROM klienci;
		
