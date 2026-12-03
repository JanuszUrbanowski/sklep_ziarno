## Stage 4: Cleaning the data

In this stage I fix the cities written in several ways and prepare
new columns for the analysis.

### Cities: preview

First, I wrote a SELECT that shows the corrected city name.
I did not change any data yet.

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

### Cities: update

The preview looks correct, so now I change the data in the table.
```sql
-- Update: apply the same correction to the table.
UPDATE klienci 
SET miasto= CASE
	WHEN LOWER(TRIM(miasto)) IN ('warszawa','w-wa') THEN 'Warszawa'
	WHEN LOWER(TRIM(miasto))='krakow' THEN 'Kraków'
	ELSE INITCAP(trim(miasto))
	END;
```
I did not use a WHERE condition, so the query updated all rows in the
table, also those that were already correct.

```sql
-- Check: only clean, unique city names should remain.
SELECT DISTINCT miasto
FROM klienci
ORDER BY 1;
```
<img width="208" height="296" alt="image" src="https://github.com/user-attachments/assets/dc6a1ab0-f6e6-4e9e-9bbe-860d66def7e3" />

After the update there are 10 different cities in the table. 

This is my own database, so I can change the data directly.
At work I would rather create a new column or a view, so I
would keep the original data.

### Price ranges

Now I checked the price range of each product. I divided the products
into four groups: "gratis", "do 50zł", "50-200zł" and "powyżej 200zł".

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

The free product is the coffee sample ("Próbka kawy"). The other
products are divided into the three price ranges. The screenshot
shows only the first rows. The most expensive products are in the
"powyżej 200zł" group.

