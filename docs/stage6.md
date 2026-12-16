## Stage 6: Answers for the manager

In this stage I join the tables and answer the first four questions from boss. Full answers need data from more than one table, so JOIN is the mail here.

### Revenue definition
From this stage on, I calculate revenue only from completed orders and without test accounts. Revenue is quantity times price from the order items. I use this definition in all the queries below.

### Question 1: 2025 vs 2024

How much did we earn in 2025 compared to 2024?
For each year, I calculated the number of orders, the revenue and the average order value.

```sql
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
```

<img width="628" height="92" alt="image" src="https://github.com/user-attachments/assets/86ea4e8e-83f8-4f5c-8b2f-023f2f92fdf1" />

Revenue grew from 1,830,117.76 zł in 2024 to 3,149,251.08 zł in 2025, which is an increase of about 72%. The number of orders also grew (from 7,177 to 11,919), while the average order value changed only a little (from 255.00 zł to 264.22 zł). This means the growth comes mostly from more orders, not from bigger orders.

## Question 2: Categories
Which categories sell best?
```sql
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
```

<img width="372" height="170" alt="image" src="https://github.com/user-attachments/assets/97bc3be0-fbd3-4ff6-9824-9d6a5795351b" />

"Kawa ziarnista" has the highest revenue in 2025 (997,750.06 zł), just before "Ekspresy" (979,970.60 zł). The difference between them is small, about 18,000 zł. The sum of all categories is 3,149,251.08 zł,which is equal to the revenue from Question 1.

### Question 3: Best customers
Who are our best customers?

I grouped the results by customer ID, not by name, because two customers can have the same first and last name. I used the revenue definition from the top of this stage.

```sql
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
```
<img width="682" height="287" alt="image" src="https://github.com/user-attachments/assets/e8b3be0a-6e5d-4ed5-ae02-38b7aed3adc2" />

The best customer is Szymon Szymański from Gdańsk, who spent 8,075.40 zł in 2025.

## Question 4: Which categories have the most returns, and why?
For each category, I calculated how many items were sold, how many were returned and what percentage that is.
```sql
SELECT pro.kategoria AS kategoria,
	   count(p.pozycja_id) AS ilosc,
	   count(zw.zwrot_id) AS ilosc_zwrotow,
	   ROUND(100.0 * COUNT(zw.zwrot_id) / COUNT(p.pozycja_id), 1) AS proc_zwrotow
FROM produkty AS  pro
JOIN pozycje AS p ON p.produkt_id=pro.produkt_id
JOIN zamowienia z ON z.zamowienie_id=p.zamowienie_id
JOIN klienci AS k ON k.klient_id=z.klient_id
LEFT JOIN zwroty AS zw ON zw.zamowienie_id=p.zamowienie_id AND zw.produkt_id=p.produkt_id
WHERE z.status = 'zrealizowane'
AND k.email NOT LIKE '%@ziarno.test'
AND p.cena > 0
GROUP BY pro.kategoria
ORDER BY proc_zwrotow DESC;
```
<img width="732" height="185" alt="image" src="https://github.com/user-attachments/assets/a9f1e49c-dfbb-417b-9450-110f76f5827e" />

Ekspresy have by far the highest return rate: 334 of 2,480 items (13.5%) were returned. This is four times more than Akcesoria (3.3%) and about ten times more than coffee and tea (1.1–1.3%). This matters, because Ekspresy are also the second-largest category by revenue in 2025.

```sql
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
```

<img width="462" height="111" alt="image" src="https://github.com/user-attachments/assets/0550b211-333a-4dfd-8738-b9161e878e36" />

Almost half of the returned coffee machines (47%) were damaged in transport, and 30% had a factory defect. Together, more than three quarters of returns were caused by delivery or product quality, not by the customer's choice.

## Products without sales

I checked which products never appeared in any order item.

```sql
SELECT p.produkt_id, p.nazwa
FROM produkty AS p
WHERE NOT exists(
	SELECT 1
	FROM pozycje AS po
	WHERE po.produkt_id=p.produkt_id
	);
```
<img width="357" height="88" alt="image" src="https://github.com/user-attachments/assets/f21905d4-c1e8-4d23-9d98-36ce5671aa02" />

Only two products have no sales: Kawa Świąteczna and Herbata Zimowa. This is expected, because I added them in Stage 2, after all the orders in the data were placed.

## Control: checking for duplicated rows

A JOIN can multiply rows and make the revenue too high. To make sure this did not happen, I calculated the revenue from Question 1 again, using only the "pozycje" table and a subquery to filter the orders.

```sql
SELECT SUM(ilosc * cena) AS przychod_kontrola
FROM pozycje
WHERE zamowienie_id IN (
    SELECT z.zamowienie_id
    FROM zamowienia AS z
    JOIN klienci AS k ON k.klient_id = z.klient_id
    WHERE z.status = 'zrealizowane'
      AND k.email NOT LIKE '%@ziarno.test'
);
```
<img width="267" height="63" alt="image" src="https://github.com/user-attachments/assets/0ff68eb8-d747-4e1f-8551-54593598080e" />

The total revenue for both years is 4,979,368.84 zł, which is equal to the sum from Question 1 (1,830,117.76 zł + 3,149,251.08 zł). The JOINs did not duplicate any rows.


## Summary

- **Revenue:** revenue grew by 72%, from 1,830,117.76 zł in 2024 to 3,149,251.08 zł in 2025. The growth comes mostly from more orders (from 7,177 to 11,919), not from bigger orders (average order value: 255.00 zł → 264.22 zł).
- **Categories:** **Kawa ziarnista** had the highest revenue in 2025, just before **Ekspresy**. Together they make about 63% of total revenue.
- **Best customers:** the top customer in 2025 was Szymon Szymański from Gdańsk, who spent 8,075.40 zł.
- **Returns:** **Ekspresy** have by far the highest return rate (13.5%), about four times more than any other category. The most common reason is (powód).
- **Control:** the revenue calculated without JOINs matches the main result, so no rows were duplicated.
