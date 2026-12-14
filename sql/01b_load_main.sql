-- ==========================================================
-- 01b_load_main.sql
-- Reload public.main from the cleaned CSV. Safe to re-run:
-- TRUNCATE keeps the table structure and the views that depend on it.
--
-- Run from the repository root so the relative path resolves:
--   psql -d <your_database> -f sql/01b_load_main.sql
-- ==========================================================

BEGIN;

TRUNCATE TABLE public.main;

\copy public.main (row_id, order_id, order_date, ship_date, ship_mode, customer_id, customer_name, segment, country, city, province, postal_code, region, product_id, category, sub_category, product_name, sales, quantity, discount, profit) FROM 'data/processed/samplesuperstore_clean.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

COMMIT;

-- Quick sanity check after loading:
SELECT COUNT(*)                  AS order_lines,
       COUNT(DISTINCT order_id)  AS orders,
       ROUND(SUM(sales), 2)      AS total_sales,
       ROUND(SUM(profit), 2)     AS total_profit
FROM public.main;
