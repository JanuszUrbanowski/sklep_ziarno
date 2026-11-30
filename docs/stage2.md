# Stage 2 – Loading and modifying data

## Goal

The database was empty, so I loaded the data from the CSV files. Then I checked that all rows were imported correctly.

## Tasks
- importing data from CSV files
- checking the number of rows
- adding new products
- changing a price
- deleting an incorrect product
- creating a table with cancelled orders


## Work
I started by importing the data in the same order as I built the tables.

<img width="657" height="652" alt="image" src="https://github.com/user-attachments/assets/12fc6c9f-913f-48dd-8c97-7e5e493a3e5f" />

I checked whether all the tables were imported correctly by counting the rows in each table and comparing them with the CSV files.

<img width="746" height="511" alt="image" src="https://github.com/user-attachments/assets/250a1ffe-5ebb-42ec-a03a-8127524bdf8b" />

The row counts match the CSV files.

## Modifying data

The shop introduced new products, changed a price and removed a product that was added by mistake. Before each UPDATE and DELETE, I ran a SELECT to make sure the WHERE clause matched only the right row.
```sql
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

-- verify the change
SELECT *
FROM produkty
WHERE produkt_id=52;

-- Herbata Testowa was added by mistake: check first, then delete
SELECT *
FROM produkty
WHERE produkt_id=54;

DELETE FROM produkty
WHERE produkt_id=54;

```

<img width="653" height="415" alt="image" src="https://github.com/user-attachments/assets/c63403c2-3695-4c05-8cd4-31b66b2bccec" />

## Copy of cancelled orders

The shop wanted to look at cancelled orders separately, so I created a new table 'zamowienia_anulowane' with a copy of these orders using CREATE TABLE AS.
```sql
CREATE TABLE zamowienia_anulowane AS
SELECT *
FROM zamowienia
WHERE status='anulowane';
```

<img width="677" height="517" alt="image" src="https://github.com/user-attachments/assets/0f4adaff-cd33-4d38-b1f2-82242d833276" />

