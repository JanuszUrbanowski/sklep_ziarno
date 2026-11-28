I am using DBeaver. First,I am create a database

Now I start creating tables. First, I create the tables that other tables will point wih a foreign key. That is why I start with the clients table. I opened the file with client data to check which columns I need. I will do the same steps for every table, so I will not describe them again.

After creating the tables, the shop asked to store product descriptions. Instead of dropping and recreating „produkty”, I added the column with ALTER TABLE, because in a real database the table would already contain data.

Indexes make searching and joining tables faster. I add them on foreign key columns because I will often join tables by these columns.

To verify the schema, I counted the columns in each table using information_schema.columns. The result matched the expected structure: klienci 8,produkty 6, zamowienia 7, pozycje 5, zwroty 5.
