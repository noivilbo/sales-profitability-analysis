-- ==========================================================
-- 09_clearance_concentration.sql
-- Where do clearance-level discounts (60% or more) sit, and how does that relate
-- to Central's margin gap? Descriptive only: association, not proof of causation.
-- Run after 01b_load_main.sql.
-- ==========================================================

-- 1. Clearance lines (60%+) by sub-category
--    Expect Binders to hold about 70% of the lines.
SELECT
    sub_category,
    COUNT(*) FILTER (WHERE discount >= 0.6)                          AS lines_60_plus,
    ROUND(100.0 * COUNT(*) FILTER (WHERE discount >= 0.6)
          / SUM(COUNT(*) FILTER (WHERE discount >= 0.6)) OVER (), 1) AS pct_of_all_60_plus,
    ROUND(SUM(sales)  FILTER (WHERE discount >= 0.6))                AS sales_60_plus,
    ROUND(SUM(profit) FILTER (WHERE discount >= 0.6))                AS profit_60_plus
FROM public.main
GROUP BY sub_category
HAVING COUNT(*) FILTER (WHERE discount >= 0.6) > 0
ORDER BY lines_60_plus DESC;

-- 2. Central by state: size, margin and clearance share
SELECT
    province,
    COUNT(*)                                                   AS order_lines,
    ROUND(SUM(sales))                                          AS sales,
    ROUND(SUM(profit))                                         AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 1)        AS margin_pct,
    COUNT(*) FILTER (WHERE discount >= 0.6)                    AS lines_60_plus,
    ROUND(SUM(profit) FILTER (WHERE discount < 0.6)
        / NULLIF(SUM(sales) FILTER (WHERE discount < 0.6), 0) * 100, 1) AS margin_without_60_plus_pct
FROM public.main
WHERE region = 'Central'
GROUP BY province
ORDER BY sales DESC;

-- 3. Central split in two groups: Texas + Illinois vs. the rest of the region
SELECT
    CASE WHEN province IN ('Texas', 'Illinois') THEN 'Texas + Illinois'
         ELSE 'Rest of Central' END                            AS central_group,
    COUNT(*)                                                   AS order_lines,
    ROUND(SUM(sales))                                          AS sales,
    ROUND(SUM(profit))                                         AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 1)        AS margin_pct,
    COUNT(*) FILTER (WHERE discount >= 0.6)                    AS lines_60_plus,
    ROUND(SUM(profit) FILTER (WHERE discount < 0.6)
        / NULLIF(SUM(sales) FILTER (WHERE discount < 0.6), 0) * 100, 1) AS margin_without_60_plus_pct
FROM public.main
WHERE region = 'Central'
GROUP BY 1
ORDER BY 1 DESC;

-- 4. Binders by region: the sub-category that carries most clearance lines
SELECT
    region,
    COUNT(*)                                            AS order_lines,
    COUNT(*) FILTER (WHERE discount >= 0.6)             AS lines_60_plus,
    ROUND(SUM(sales))                                   AS sales,
    ROUND(SUM(profit))                                  AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 1) AS margin_pct
FROM public.main
WHERE sub_category = 'Binders'
GROUP BY region
ORDER BY margin_pct;