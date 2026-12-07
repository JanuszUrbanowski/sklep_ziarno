## Stage 6: Answers for the manager

In this stage I join the tables and answer the first four questions from boss. Full answers need data from more than one table, so JOIN is the mail here.

### Revenue definition
From this stage on, I calculate revenue only from completed orders and without test accounts. Revenue is quantity times price from the order items. I use this definition in all the queries below.

### Question 1: 2025 vs 2024

My task is to calculate, for each year, the number of orders, the revenue and the average order value, and to check how much the revenue grew.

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

Revenue grew from 1,830,117.76 zł in 2024 to 3,149,251.08 zł in 2025, which is an increase of about 72%. The number of orders also grew (from 7,177 to 11,919), while the average order value changed only a little (from 255.00 zł to 264.22 zł). This means the growth comes
mostly from more orders, not from bigger orders.

### Question 2: Categories
My task is to find the revenue in 2025 by product category.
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

My task is to find the 10 customers who spent the most in 2025, with their first name, last name and city.

I joined orders with order items and customers, and used GROUP BY on the customer. Igrouped by customer ID, because two customers can have the same first and last name. I used SUM(quantity * price) to calculate how much each customer spent, ORDER BY from the highest amount and LIMIT 10 to take only the top 10. I filter by status "zrealizowane", exclude the test accounts (@ziarno.test) and take only the year 2025, to follow the revenue definition.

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




