-- ==========================================================
-- 07_clearance_by_region.sql
-- Share of order lines at clearance-level discounts (60% or more) in each region.
-- Run after 01b_load_main.sql.
-- ==========================================================
SELECT region,
       COUNT(*)                                    AS order_lines,
       COUNT(*) FILTER (WHERE discount >= 0.6)     AS lines_60_plus,
       ROUND(100.0 * COUNT(*) FILTER (WHERE discount >= 0.6) / COUNT(*), 1) AS pct_of_lines
FROM public.main
GROUP BY region
ORDER BY pct_of_lines DESC;