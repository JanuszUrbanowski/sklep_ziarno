# Stage 4 – Cleaning the data

## Goal
In this stage I fix the cities written in several ways and prepare new columns for the analysis.

## Cities: preview

First, I wrote a SELECT that shows the corrected city name. I did not change any data yet.

```sql
-- I am checking how the corrected city names will look.
-- I remove spaces, change the text to lower case and fix
-- "warszawa", "W-wa" and "Krakow"
SELECT DISTINCT miasto,
CASE
	WHEN LOWER(TRIM(miasto)) IN ('warszawa','w-wa') THEN 'Warszawa'
	WHEN LOWER(TRIM(miasto))='krakow' THEN 'Kraków'
	ELSE INITCAP(trim(miasto))
END AS miasto_poprawione
FROM klienci;
```
<img width="407" height="390" alt="image" src="https://github.com/user-attachments/assets/9258fa01-9a72-4d6a-bfdb-c5310b7d373e" />

I show the original city next to the corrected one, so I can compare
them. After the correction there are 10 different cities.

## Cities: update

The preview looked correct, so I changed the data in the table.

```sql
-- Update: apply the same correction to the table.
UPDATE klienci 
SET miasto= CASE
	WHEN LOWER(TRIM(miasto)) IN ('warszawa','w-wa') THEN 'Warszawa'
	WHEN LOWER(TRIM(miasto))='krakow' THEN 'Kraków'
	ELSE INITCAP(trim(miasto))
	END;
```
I did not use a WHERE condition, so the query updated all rows in the table, also those that were already correct.

```sql
-- Check: only clean, unique city names should remain.
SELECT DISTINCT miasto
FROM klienci
ORDER BY 1;
```
<img width="208" height="296" alt="image" src="https://github.com/user-attachments/assets/dc6a1ab0-f6e6-4e9e-9bbe-860d66def7e3" />

After the update there are 10 different cities in the table. 

This is my own database, so I can change the data directly. At work I would rather create a new column or a view, so I would keep the original data.

### Price ranges

Next, I checked the price range of each product. I divided the products into four groups: "gratis", "do 50zł", "50-200zł" and "powyżej 200zł".

```sql
SELECT nazwa, cena_katalogowa,
	CASE
		WHEN cena_katalogowa=0 THEN 'gratis'
		WHEN cena_katalogowa<50 THEN 'do 50zł'
		WHEN cena_katalogowa<=200 THEN '50-200zł'
		ELSE 'powyżej 200zł'
	END AS przedzial
FROM produkty
ORDER BY cena_katalogowa;
```

<img width="593" height="660" alt="image" src="https://github.com/user-attachments/assets/5d65e886-33cd-4e2e-9213-a49954a3b5a4" />

The free product is the coffee sample ("Próbka kawy"). The other products are divided into the three price ranges. The screenshot shows only the first rows. The most expensive products are in the "powyżej 200zł" group.

## Dates

I prepared date columns for the analysis. For each order I show the year, the month and the day of the week. For each customer I calculate how many days they have been with us on 31 December 2025.

```sql
SELECT zamowienie_id, data_zamowienia,
	EXTRACT(YEAR FROM data_zamowienia) AS rok,
    EXTRACT(MONTH FROM data_zamowienia) AS miesiac,
	EXTRACT(ISODOW FROM data_zamowienia) AS dzien_tygodnia
FROM zamowienia
ORDER BY zamowienie_id;
```
<img width="940" height="563" alt="image" src="https://github.com/user-attachments/assets/6f4e00b2-08cc-4b36-b81e-8774e6d0d7b1" />


```sql
SELECT klient_id,imie,nazwisko, DATE '2025-12-31'-data_rejestracji AS dni_jako_klient
from klienci
WHERE data_rejestracji IS NOT NULL;
```

<img width="676" height="572" alt="image" src="https://github.com/user-attachments/assets/13adf2af-1f71-4e5e-8249-fe203fa6f401" />

This shows how long each customer has been with the shop. It can help to compare new and loyal customers.

## Text

Next, I checked the customer emails. For each customer I showed the email
in lower case and only the domain.

```sql
-- I use LOWER to change the email to lower case, and SPLIT_PART
-- to take the part after the "@".
SELECT email,
	   LOWER(email) AS email_male_litery,
	   SPLIT_PART(LOWER(email),'@',2) AS domena
FROM klienci;
```

<img width="707" height="590" alt="image" src="https://github.com/user-attachments/assets/a1f1678f-84cb-4963-ac11-e12914149e8a" />

The domain shows which email providers our customers use. It also makes it easy to find the test accounts ('ziarno.test')

## Numbers

I calculated the price of each product after a 10% discount.

```sql
-- I use ROUND to round the result to 2 decimal places (grosze).
SELECT produkt_id,nazwa,cena_katalogowa,ROUND(cena_katalogowa*0.90,2) AS cena_po_rabacie
FROM produkty;
```

<img width="840" height="588" alt="image" src="https://github.com/user-attachments/assets/5dd146f8-2bf7-40bc-b8db-c6a674e89ecb" />

This shows how the prices would look during a 10% sale.

## Summary

I cleaned the city names (10 different cities now) and prepared new columns for the analysis: price ranges, date parts, customer tenure, email domains and prices after a 10% discount.
