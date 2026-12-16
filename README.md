# Ziarno – SQL analysis of an online coffee shop

In this project, I play the role of the first data analyst at an online shop that sells coffee, tea and brewing accessories. I got files from the shop's system and a message from my boss. I have to build a database from these files, load the data, explore and clean it, and then answer business questions.

## Business questions
My boss asked me these questions:
1.	How much did we earn in 2025 compared to 2024?
2.	Which categories sell best?
3.	Who are our best customers?
4.	Which categories have the most returns, and why?
5.	Do customers from the KAWA30 campaign come back to us?
6.	How many regular customers stopped buying? I want to write to them.
7.	In the end, I want a dashboard with monthly sales by category.

## **Tools**
PostgreSQL, DBeaver

## Data
The data comes from five CSV exports from the shop's system (fictional data).
- **klienci** (6,057 rows) – customers: contact details, city, registration date, acquisition source, marketing consent
- **produkty** (51 rows) – products: name, category, list price, active flag
- **zamowienia** (20,346 rows) – orders: customer, order date and time, status, discount code, sales channel, delivery cost
- **pozycje** (40,515 rows) – order items: product, quantity and price per unit actually paid (after discount)
- **zwroty** (829 rows) – returns: order, returned product, return date, reason

The 'zamowienia'  table has no order value column. Revenue is calculated from 'pozycje' as quantity x price.

## Approach

**Preparation**
- Stage 1 – building the database: tables, keys, constraints and indexes -> [details](docs/stage1.md)
- Stage 2 – loading data from CSV files, practising INSERT, UPDATE and DELETE -> [details](docs/stage2.md)

**Data quality**
- Stage 3 – exploring the data and looking for quality issues -> [details](docs/stage3.md)
- Stage 4 – cleaning the data -> [details](docs/stage4.md)

**Analysis**
- Stage 5 – calculating first statistics -> [details](docs/stage5.md)
- Stage 6 – joining tables and answering questions 1–4 -> [details](docs/stage6.md)
- Stage 7 – answering questions 5–6 and creating a view for the sales dashboard (question 7) ->[details](docs/stage7.md)

**Summary**
- Stage 8 – validating the results and writing a summary for the Head of E-commerce ->[details](docs/stage8.md)
