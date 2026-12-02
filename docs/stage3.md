# Stage 3 – Data exploration

## Goal

Before calculating anything for the shop, I needed to understand what was in the tables. I explored the data to find values that could break the results later.

## Tasks

- checking unique values in key columns (order status, sales channel, product category, return reason)
- finding cities written in different ways
- finding test accounts
- counting orders with and without a discount code, and with the KAWA30 code
- finding the most expensive and inactive products
- counting orders from December 2025 and cancelled orders in 2025
- checking order items with a price of 0

 
 ## Findings
 
### Values in key columns

```sql
SELECT DISTINCT status
FROM zamowienia;

SELECT DISTINCT kanal
FROM zamowienia;

SELECT DISTINCT kategoria
FROM produkty;

SELECT DISTINCT powod
FROM zwroty
ORDER BY powod;
```
<details>
<summary>Show results</summary>
<img width="403" height="316" alt="image" src="https://github.com/user-attachments/assets/909a9074-be67-4b5a-8034-ee8adab59946" />
<img width="390" height="296" alt="image" src="https://github.com/user-attachments/assets/1efee81c-25cb-4fbb-8761-28953ecd6fe5" />
<img width="416" height="350" alt="image" src="https://github.com/user-attachments/assets/9027e7c2-6c89-4855-a502-30ffa04d50dd" />
<img width="440" height="373" alt="image" src="https://github.com/user-attachments/assets/d04cf46c-4cc1-415d-8210-95819c95d970" />
</details>

Each column has a small, consistent set of values, with no duplicates written in different ways. These columns do not need cleaning.


### Cities

I listed all unique city names to check if any city was written in different ways.
```sql
SELECT DISTINCT miasto
FROM klienci
ORDER BY miasto;
```
<img width="220" height="392" alt="image" src="https://github.com/user-attachments/assets/c03f23cf-911e-4ec4-8cef-ecace01b3898" />


There are 14 different values, but only 10 real cities:
- **Kraków** – 'Krakow','Kraków'
- **Warszawa** – 'Warszawa','W-wa','warszawa'
- **Wrocław** – appears twice and looks the same, so the difference is probably an extra space

I will clean these values in Stage 4.


### Test accounts

I searched for customers with an email address ending in '@ziarno.test'. These are test accounts, not real customers.
```sql
SELECT klient_id
FROM klienci
WHERE email LIKE '%@ziarno.test'
```
<img width="225" height="338" alt="image" src="https://github.com/user-attachments/assets/893773bc-67ec-40dc-9289-2bdbef9bb49b" />

I found 12 test accounts. They should not be included in the analysis, because they would distort the results. I will handle them in Stage 4.

### Discount codes

Next, I checked the discount codes in the orders table. I wanted to
see which codes exist and how many orders used them.

```sql
-- I am checking which discount codes exist and how the absence of
-- a discount code is stored in the data.
SELECT kod_rabatowy, COUNT(*)
FROM zamowienia
GROUP BY kod_rabatowy
ORDER BY COUNT(*) DESC
```
<img width="375" height="151" alt="image" src="https://github.com/user-attachments/assets/e549c522-0488-4f5b-a722-95e904e18db6" />

```sql
-- The empty value is stored as an empty text (''), not as NULL.
-- So I count orders with and without a code using this empty value.
SELECT
    COUNT(*) FILTER (WHERE kod_rabatowy <> '')    AS z_kodem,
    COUNT(*) FILTER (WHERE kod_rabatowy = '')     AS bez_kodu,
    COUNT(*) FILTER (WHERE kod_rabatowy = 'KAWA30') AS z_kawa30
FROM zamowienia;
```
<img width="518" height="73" alt="image" src="https://github.com/user-attachments/assets/4bfe0cd8-683e-4953-a1da-7b2a47f2f9cc" />

### Products


Now I looked at the products table. I checked which products are the
most expensive and which products are not active.

```sql
SELECT produkt_id,nazwa,cena_katalogowa
FROM produkty
ORDER BY cena_katalogowa DESC
LIMIT 10;
```
<img width="606" height="305" alt="image" src="https://github.com/user-attachments/assets/5464132f-023a-43a4-8ead-0bc9399b4d5a" />

The most expensive product is "Ekspres przelewowy" (2,126.99 zł).
The top 10 includes coffee machines, a grinder, a tamper, a kettle,
a French press, an AeroPress and paper filters. These are
equipment and accessories, not coffee beans. The prices look
realistic, so I do not see any errors here.

```sql
SELECT produkt_id,nazwa,cena_katalogowa,aktywny
FROM produkty
WHERE aktywny IS NOT true;
```

<img width="735" height="123" alt="image" src="https://github.com/user-attachments/assets/9ce349b1-4ad3-4f48-9294-9625e7e7ff02" />
There are 3 inactive products: "Młynek do jaśminowej", "Assam"
and "Młynek elektryczny". These products are no longer sold,
but they can still appear in old orders. 


### dates

Now I checked the dates in the orders. I counted how many orders
were placed in December 2025 and how many orders were cancelled
in 2025.

```sql
WHERE data_nadania >= '2025-12-01'
AND data_nadania < '2026-01-01
```
<img width="247" height="65" alt="image" src="https://github.com/user-attachments/assets/6b01ff56-ffa2-4cfa-8d0e-a264176d495b" />

```sql
SELECT count(*) AS anulowane_2025
FROM zamowienia_anulowane
WHERE data_zamowienia >='2025-01-01'
AND data_zamowienia <'2026-01-01';
```

<img width="273" height="75" alt="image" src="https://github.com/user-attachments/assets/246cdd6e-8ca7-4668-9061-936c8ea920f3" />

1,503 orders were placed in December 2025, and 719 orders were
cancelled in 2025.

### Items with a price of 0 zł

I looked for order items with a price of 0 zł.
```sql
SELECT DISTINCT p.produkt_id,pr.nazwa
FROM pozycje p
JOIN produkty pr ON pr.produkt_id=p.produkt_id
WHERE p.cena=0;
```

<img width="365" height="73" alt="image" src="https://github.com/user-attachments/assets/015c1fc1-b2be-4057-a4b2-0d110f7294ea" />

There is only one such product: "Próbka kawy" (product_id 51).
This is not an error. It is a free coffee sample added to
orders. I will not remove these items, because they make business
sense.
