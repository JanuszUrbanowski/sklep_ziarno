# Stage 7 – Campaigns and the sales view

## Goal

In this stage, I answered the last three questions from my boss. I checked if customers from the KAWA30 campaign come back, found customers for the "Wracamy" campaign and created a view with monthly sales by category, which will be the base for the dashboard.

## Warm-up: products above the average price
```sql
SELECT produkt_id, nazwa, cena_katalogowa
FROM produkty
WHERE cena_katalogowa > (
    SELECT AVG(cena_katalogowa)
    FROM produkty
)
ORDER BY cena_katalogowa DESC;
```

<img width="590" height="312" alt="image" src="https://github.com/user-attachments/assets/c58be167-16ba-4527-be79-4ff14f830bde" />

## Question 5 – Do KAWA30 customers come back?

Do customers from the KAWA30 campaign come back to us?

I compared new customers whose first order was placed in September or October 2025: those who used the KAWA30 code in their first order and those who did not.

I used MIN(data_zamowienia) to find the first order of each customer, because the first order is the one with the earliest date. I used HAVING for the date condition, because an aggregate function cannot be used in WHERE. The subquery only gives the date of the first order, not the order itself. To check if the first order had the KAWA30 code, I joined the result back to zamowienia by customer and date. This way I found that order and could read its discount code.

```sql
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
```

<img width="502" height="101" alt="image" src="https://github.com/user-attachments/assets/7426dd87-b434-4b13-965d-8980836414b2" />

Only 10 of 154 KAWA30 customers (about 6.5%) came back, compared to 112 of 548 customers without the code (about 20.4%). Customers from the KAWA30 campaign come back about three times less often.

## Question 6 – "Wracamy" campaign

How many regular customers stopped buying?

I looked for customers who meet three conditions:
- they agreed to marketing emails,
- they placed at least two completed orders,
- they did not place any completed order in the last 180 days before 31 December 2025.

I excluded the test accounts.

```sql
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
```

<img width="227" height="82" alt="image" src="https://github.com/user-attachments/assets/a2645298-0f8b-458d-95f7-b7944e810655" />

451 customers meet all three conditions. Marta can send the "Wracamy" campaign to them.

## Question 7 – Monthly sales view

In the end, I want a dashboard with monthly sales by category.

I created a view with three columns: month, category and revenue. I used a view instead of a normal query, because a dashboard can read from it at any time and always get current data. The revenue definition (completed orders, no test accounts) is saved in one place, so every report built on this view uses the same numbers as Stage 6.

```sql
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
```

To check the view, I selected all rows from it.

```sql
SELECT *
FROM v_sprzedaz_miesieczna
ORDER BY miesiac, przychod DESC;
```

<img width="556" height="428" alt="image" src="https://github.com/user-attachments/assets/7f2170c4-0b10-4bc0-b142-1866e38acad0" />

The view has 120 rows: 24 months (2024–2025) × 5 categories.


## Summary
- **KAWA30:** customers from the KAWA30 campaign come back about three times less often than other new customers (6.5% vs 20.4%). The campaign brought new customers, but most of them did not stay.
- **"Wracamy" campaign:** 451 regular customers with marketing consent stopped buying in the last 180 days of 2025. They are the target group for the campaign.
- **Sales view:** the view v_sprzedaz_miesieczna has monthly revenue by category for 2024–2025 (120 rows). It uses the same revenue definition as Stage 6 and is ready to be used for the dashboard.
