# Stage 8 - Checks and the summary note

## Goal
Before sending any numbers to the Head of E-commerce, I checked if they are correct. Then I wrote a short summary note with the main results and recommendations.

## Check 1 – Number of rows in the view

The view should have one row for each month and category: 24 months x 5 categories = 120 rows. If a month or a category was missing, or if a row  was duplicated, the number would be different.

```sql


--number of rows
SELECT count(*)
FROM v_sprzedaz_miesieczna;
```
The view has 120 rows, so no month or category is missing.

<img width="195" height="70" alt="image" src="https://github.com/user-attachments/assets/0704ac46-5fd9-47bf-ab6a-c65186c4e5b5" />

## Check 2 – Revenue reconciliation

The total revenue in the view must be equal to the revenue from Stage 6. If the view used a different filter or duplicated rows, the sums would not match.

```sql
SELECT 
	(SELECT SUM(przychod) FROM v_sprzedaz_miesieczna) AS suma_z_widoku,
	(SELECT SUM(p.ilosc*p.cena)
		FROM pozycje AS p 
		JOIN zamowienia AS z ON p.zamowienie_id=z.zamowienie_id
		JOIN klienci AS k ON k.klient_id=z.klient_id
		WHERE z.status='zrealizowane' 
			AND k.email NOT LIKE '%@ziarno.test') AS suma_kontrola;
```

<img width="502" height="110" alt="image" src="https://github.com/user-attachments/assets/38fbed70-7f67-4a21-835e-7a347555ca12" />

Both sums are 4,979,368.84 zł, so the view uses the same revenue definition as Stage 6.

## Check 3 – Unique order IDs

Each order should appear only once in the zamowienia table. If an order ID was duplicated the order would be counted twice and the revenue would be too high. I compared the number of rows with the number of unique order IDs.

```sql
SELECT count(*) AS wiersze,count(DISTINCT zamowienie_id) AS rozne_zamowienia
FROM zamowienia;
```

<img width="422" height="71" alt="image" src="https://github.com/user-attachments/assets/7636258b-d7e6-4878-a50e-fe32ab609093" />

Both numbers are 20,346, so there are no duplicated orders.

## Check 4 – Customers or accounts?

One person can have more than one account, for example if they registered twice with the same email written in a different way. I compared the number of accounts with the number of unique emails in lower case.

```sql
SELECT COUNT(*) AS liczba_kont, COUNT(DISTINCT LOWER(email)) AS liczba_osob
FROM klienci;
```

<img width="392" height="71" alt="image" src="https://github.com/user-attachments/assets/99c0d039-d55c-4d5a-8ef7-f703f2aa71bf" />

There are 6,057 accounts but only 6,012 unique emails. This means there are 45 extra accounts that belong to people who already have one. In Stage 6 and Stage 7 I counted accounts, not people, so:
- some people could get the "Wracamy" email twice,
- the top 10 customers could be a bit different, because one person's spending can be split between two accounts.


## Check 5 – Silent errors

Silent errors do not show any error message, but they give wrong numbers. I reviewed my queries for the most common ones:
-  BETWEEN can lose orders from the last day of the period. I used >= and < for all date ranges.
- dividing two COUNT results can round the result down to 0. I used 100.0 * when calculating percentages.
-  AVG ignores empty values, which can change the result. The columns I averaged have no NULL values.
-  is checked before OR, so a condition can include wrong rows. I did not use OR in my conditions.
-  a "not equal" condition skips rows with NULL. I did not use <> on columns with empty values.
-  counts rows, not customers or orders. I used COUNT(DISTINCT ...) where one order could have several rows, and Check 4 shows that accounts are not the same as people.


All checks passed. The final results and recommendations are in the [summary note](summary_note.md).
