## Stage 5: calculating first statistics

The data is clean, so now I can start counting. In this stage I answer simple questions using one table at a time:
how many, what is the average, how many in each group.

### Orders by status and channel

My task is to count the orders by status and by channel. That is why I used GROUP BY on two columns: status and channel. Thanks to this I can see the cancelled and completed orders separately, for the website and for the app.

```sql
SELECT status,kanal, count (*) AS zamowienia
FROM zamowienia
GROUP BY status, kanal
ORDER BY status,kanal;
```
<img width="480" height="145" alt="image" src="https://github.com/user-attachments/assets/b309e30f-387c-4a7b-8890-0f66a6a55014" />

### Cities with more than 200 customers

My task is to find the cities with more than 200 customers. That is why I used GROUP BY on the city and HAVING with COUNT(*) > 200, because I filter the groups after counting them.

```sql
SELECT miasto,count (*)
FROM klienci
GROUP BY miasto
HAVING count(*)>200;
```
<img width="325" height="287" alt="image" src="https://github.com/user-attachments/assets/47de7f0e-a455-4ea9-bff2-967bcac91034" />

Warszawa has 1,477 customers, which is more than any other city.

### Prices by category

My task is to calculate the number of products, the average price, the lowest price and the highest price in each category. That is why I used GROUP BY on the category and the functions COUNT, AVG, MIN and MAX.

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

The lowest price in "Akcesoria" is 0, which is the free coffee sample
from Stage 3. It is not an error

### Value of all order items

My task is to calculate the number of items, the number of items sold and the total value. That is why I used COUNT, SUM(quantity) and SUM(quantity * price). This sum also includes cancelled orders and test accounts, so I will correct it next stage.
```sql
SELECT count(*) AS pozycje,
	   SUM(ilosc) AS sztuki,
	   SUM(ilosc*cena) AS wartosc
FROM pozycje; 
```
<img width="470" height="65" alt="image" src="https://github.com/user-attachments/assets/88b2b699-2103-470a-8577-6846f12e2b06" />


### Orders month by month in 2025

My task is to count the orders in each month of 2025. That is why I used DATE_TRUNC to group the dates by month and a WHERE condition to take only the year 2025.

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

### Returns by reason

My task is to count the returns by reason. That is why I used GROUP BY on the return reason.

```sql
SELECT powod, count (*) AS ilosc
FROM zwroty
GROUP BY powod
ORDER BY ilosc DESC;
```

<img width="367" height="192" alt="image" src="https://github.com/user-attachments/assets/b2710484-dd60-4e5d-b963-36076f8c0184" />

### Customers with more than 10 orders

My task is to find how many customers placed more than 10 orders. That is why I used GROUP BY on the customer and HAVING COUNT(*) > 10. This gives me a list of these customers, so I put it in a subquery and count the rows with COUNT(*) to get one number.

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

