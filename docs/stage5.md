# Stage 5 – Calculating first statistics

## Goal

The data is clean, so now I can start counting. In this stage I answer simple questions using one table at a time:
how many, what is the average, how many in each group.

## Orders by status and channel

I counted the orders by status and by channel. I used GROUP BY on two columns, so I could see the cancelled and completed orders separately for the website and for the app.

```sql
SELECT status,kanal, count (*) AS zamowienia
FROM zamowienia
GROUP BY status, kanal
ORDER BY status,kanal;
```
<img width="480" height="145" alt="image" src="https://github.com/user-attachments/assets/b309e30f-387c-4a7b-8890-0f66a6a55014" />

Most completed orders come from the website (13,354, about 70%). The share of cancelled orders is almost the same in both channels (about 6%), so the app does not cause more cancellations.

## Cities with more than 200 customers

I looked for the cities with more than 200 customers. I used HAVING, because the condition applies to groups after counting, not to single rows.

```sql
SELECT miasto,count (*)
FROM klienci
GROUP BY miasto
HAVING count(*)>200;
```
<img width="325" height="287" alt="image" src="https://github.com/user-attachments/assets/47de7f0e-a455-4ea9-bff2-967bcac91034" />

Warszawa has 1,477 customers, which is more than any other city.

## Prices by category

I calculated the number of products and the average, lowest and highest price in each category.

```sql
SELECT kategoria, 
	   count(*) AS liczba_produktow,
	   ROUND(AVG(cena_katalogowa),2) AS avg,
	   MIN(cena_katalogowa) AS najniższa_cena,
	   MAX(cena_katalogowa) AS najwyższa_cena
FROM produkty
GROUP BY kategoria;
```

<img width="881" height="165" alt="image" src="https://github.com/user-attachments/assets/0ebac221-16d4-45c0-8a82-682ab1b617fe" />

The lowest price in "Akcesoria" is 0, which is the free coffee sample from Stage 3. It is not an error

## Value of all order items

I calculated the number of order items, the number of units sold and the total value. This sum also includes cancelled orders and test accounts, so I corrected it in Stage 6.

```sql
SELECT count(*) AS pozycje,
	   SUM(ilosc) AS sztuki,
	   SUM(ilosc*cena) AS wartosc
FROM pozycje; 
```
<img width="470" height="65" alt="image" src="https://github.com/user-attachments/assets/88b2b699-2103-470a-8577-6846f12e2b06" />


## Orders month by month in 2025

I counted the orders in each month of 2025. I used DATE_TRUNC to group the dates by month.

```sql
SELECT DATE_TRUNC('month',data_zamowienia)::date AS miesiac, 
	   count (*) AS zamowienia
FROM zamowienia
WHERE data_zamowienia >= '2025-01-01'
AND   data_zamowienia<'2026-01-01'
GROUP BY DATE_TRUNC('month', data_zamowienia)
ORDER BY miesiac;
```
<img width="367" height="335" alt="image" src="https://github.com/user-attachments/assets/1aa05d1c-a8de-41b4-b052-519b40a88113" />

## Returns by reason

I counted the returns by reason.

```sql
SELECT powod, count (*) AS ilosc
FROM zwroty
GROUP BY powod
ORDER BY ilosc DESC;
```

<img width="367" height="192" alt="image" src="https://github.com/user-attachments/assets/b2710484-dd60-4e5d-b963-36076f8c0184" />

## Customers with more than 10 orders

I counted how many customers placed more than 10 orders. 'HAVING COUNT(*) > 10' gives a list of these customers, so I put it in a subquery and counted the rows to get one number.

```sql
SELECT count (*) AS klienci_z_ponad_10_zamowieniami
FROM(
	SELECT klient_id
	FROM zamowienia
	GROUP BY klient_id
	HAVING COUNT(*)>10
) AS aktywni;
```
<img width="387" height="61" alt="image" src="https://github.com/user-attachments/assets/8b02bbbb-e500-4fa9-acd2-2307f0928370" />

## Summary

- **Channels:** about 70% of completed orders come from the website. The share of cancelled orders is almost the same for the website and the app (about 6%).
- **Customers:** all 10 cities have more than 200 customers. Warszawa is by far the largest (1,477 customers, about a quarter of all), followed by Kraków (752).
- **Prices:** Ekspresy are much more expensive than other categories (average 574.62 zł, up to 2,126.99 zł). In other categories the average price is below 100 zł.
- **Order items:** the total value of all items is 5,306,139.31 zł, but this includes cancelled orders and test accounts. The correct revenue is calculated in Stage 6.
- **Orders in 2025:** the number of orders grew almost every month, from 796 in January to 1,503 in December, almost twice as many.
- **Returns:** the most common reason is damage in transport (275 of 829 returns, about one third).
- **Loyal customers:** 359 customers placed more than 10 orders.
