# Stage 1 – Database schema
I am using DBeaver. First, I am create a database

<img width="945" height="700" alt="image" src="https://github.com/user-attachments/assets/fb550dad-a559-4658-8f57-799858b5ba2b" />

Now I start creating tables. First, I create the tables that other tables will point with a foreign key. That is why I start with the clients table. I open the file with client data to check which columns I need. I will do the same steps for every table, so I will not describe them again.

<img width="945" height="694" alt="image" src="https://github.com/user-attachments/assets/d887c506-d73c-4cee-81c7-7888729416f9" />

````sql
CREATE TABLE klienci(
klient_id integer PRIMARY KEY,
imie text NOT NULL,
nazwisko text  NOT NULL,
email text NOT NULL,
miasto text,
data_rejestracji date  NOT NULL,
zrodlo_pozyskania text,
zgoda_marketingowa boolean NOT NULL DEFAULT false
);


CREATE TABLE produkty(
produkt_id integer PRIMARY KEY,
nazwa text NOT NULL, 
kategoria text NOT NULL,
cena_katalogowa numeric(10,2) NOT NULL CHECK(cena_katalogowa>=0), -- numeric because it is money and must be exact, 2 digits after the dot
aktywny boolean NOT NULL DEFAULT true
);


CREATE TABLE zamowienia(
zamowienie_id integer PRIMARY KEY,
klient_id integer NOT NULL REFERENCES klienci (klient_id),
data_zamowienia timestamp NOT NULL, -- timestamp because the data has both date and time
status text NOT NULL,
kod_rabatowy text,
kanal text NOT NULL,
koszt_dostawy numeric(10,2) NOT NULL DEFAULT 0  -- numeric because it is money and must be exact, 2 digits after the dot
);

CREATE TABLE pozycje(
pozycja_id integer PRIMARY KEY, 
zamowienie_id integer NOT NULL  REFERENCES zamowienia(zamowienie_id),
produkt_id integer NOT NULL  REFERENCES produkty(produkt_id),
ilosc integer NOT NULL  CHECK(ilosc>0),
cena numeric(10,2) NOT NULL CHECK (cena>=0)
);


CREATE TABLE zwroty(
zwrot_id integer PRIMARY KEY,
zamowienie_id integer NOT NULL REFERENCES zamowienia(zamowienie_id),
produkt_id integer NOT NULL REFERENCES produkty(produkt_id),
data_zwrotu date NOT NULL ,
powod text
);
````

After creating the tables, the shop asked to store product descriptions. Instead of dropping and recreating 'produkty', I added the column with ALTER TABLE, because in a real database the table would already contain data.
````sql
ALTER TABLE produkty ADD COLUMN opis text;
````

Indexes make searching and joining tables faster. I add them on foreign key columns because I will often join tables by these columns.
````sql
-- Find orders of one client faster
CREATE INDEX idx_zamowienia_klient ON zamowienia(klient_id);

-- Find items of one order faster
CREATE INDEX idx_pozycje_zamowienie ON pozycje(zamowienie_id);
````

To verify the schema, I counted the columns in each table using 'information_schema.columns'. The result matched the expected structure: klienci 8,produkty 6, zamowienia 7, pozycje 5, zwroty 5.
````sql
SELECT table_name, COUNT(*) AS kolumny
FROM information_schema.columns
WHERE table_schema = 'public'
GROUP BY table_name
ORDER BY table_name;
````
<img width="901" height="548" alt="image" src="https://github.com/user-attachments/assets/d68e1734-76d8-4ee1-b7a2-51bcc1d7a289" />
