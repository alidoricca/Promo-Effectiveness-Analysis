-- 03  Small summary tables for Power BI
-- Each fact table adds up to the same totals. "matched" columns cover only
-- promoted rows that have a normal week to compare with.

DROP TABLE IF EXISTS promo_measures, fact_week, fact_store, fact_product, store_weeks, dim_week, dim_time, dim_product, fact_example;

CREATE TEMP TABLE promo_measures AS
SELECT
    category, store, upc, week,
    CASE WHEN week < 149 THEN 1 ELSE 2 END AS period_key,
    -- quarter and period together, because the July 1992 change falls inside a quarter
    TO_CHAR(DATE '1989-09-14' + (week - 1) * 7, 'YYYY"Q"Q') || '-' || CASE WHEN week < 149 THEN 1 ELSE 2 END AS time_key,
    CASE WHEN sale_code IN ('B', 'S', 'C', 'Uncoded') THEN sale_code ELSE 'Other' END AS promo_key,
    units, revenue, gross_profit,
    (gross_profit < 0)::INT AS loss_rows,
    (sale_code <> 'Uncoded' AND normal_weeks >= 4) AS matched,
    unit_price, normal_units, normal_revenue, normal_profit,
    (gross_profit > normal_profit)::INT AS beat_normal,
    -- what the promoted units would have cost, and sold for, in a normal week
    units * (normal_revenue - normal_profit) / normal_units AS cost_at_normal,
    units * normal_revenue / normal_units                   AS revenue_at_normal_price
FROM promotion_lift;

CREATE TABLE fact_week AS
SELECT week, category, promo_key,
    COUNT(*) AS sales_rows, SUM(units) AS units, SUM(revenue) AS revenue, SUM(gross_profit) AS gross_profit, SUM(loss_rows) AS loss_rows,
    COUNT(*) FILTER (WHERE matched) AS matched_rows,
    SUM(units) FILTER (WHERE matched) AS matched_units,
    SUM(revenue) FILTER (WHERE matched) AS matched_revenue,
    SUM(gross_profit) FILTER (WHERE matched) AS matched_profit,
    SUM(normal_units) FILTER (WHERE matched) AS normal_units,
    SUM(normal_revenue) FILTER (WHERE matched) AS normal_revenue,
    SUM(normal_profit) FILTER (WHERE matched) AS normal_profit,
    SUM(cost_at_normal) FILTER (WHERE matched) AS cost_at_normal,
    SUM(revenue_at_normal_price) FILTER (WHERE matched) AS revenue_at_normal_price,
    SUM(beat_normal) FILTER (WHERE matched) AS beat_normal
FROM promo_measures GROUP BY week, category, promo_key;

CREATE TABLE fact_store AS
SELECT store, time_key, category, promo_key,
    SUM(units) AS units, SUM(revenue) AS revenue, SUM(gross_profit) AS gross_profit
FROM promo_measures GROUP BY store, time_key, category, promo_key;

-- Which weeks each store has sales in. Used to count observed weeks.
CREATE TABLE store_weeks AS
SELECT DISTINCT store, week FROM promo_measures;

CREATE TABLE fact_product AS
SELECT category, upc, period_key, promo_key,
    SUM(units) AS units, SUM(revenue) AS revenue, SUM(gross_profit) AS gross_profit,
    COUNT(*) FILTER (WHERE matched) AS matched_rows,
    SUM(units) FILTER (WHERE matched) AS matched_units,
    SUM(revenue) FILTER (WHERE matched) AS matched_revenue,
    SUM(gross_profit) FILTER (WHERE matched) AS matched_profit,
    SUM(normal_units) FILTER (WHERE matched) AS normal_units,
    SUM(normal_profit) FILTER (WHERE matched) AS normal_profit,
    SUM(cost_at_normal) FILTER (WHERE matched) AS cost_at_normal,
    SUM(beat_normal) FILTER (WHERE matched) AS beat_normal
FROM promo_measures GROUP BY category, upc, period_key, promo_key;

-- Week 1 starts on Thursday 14 September 1989 (data manual, week table).
CREATE TABLE dim_week AS
SELECT
    week,
    week_start,
    TO_CHAR(week_start, 'YYYY"Q"Q') || '-' || CASE WHEN week < 149 THEN 1 ELSE 2 END AS time_key
FROM GENERATE_SERIES(1, 399) AS week
CROSS JOIN LATERAL (SELECT DATE '1989-09-14' + (week - 1) * 7 AS week_start) d;

CREATE TABLE dim_time AS
SELECT DISTINCT
    time_key,
    TO_CHAR(week_start, 'YYYY "Q"Q') AS quarter,
    -- the first two weeks of July 1992 count with H1, so each half year sits on one side of the change
    TO_CHAR(week_start, 'YYYY') || CASE WHEN EXTRACT(MONTH FROM week_start) <= 6 OR time_key = '1992Q3-1' THEN ' H1' ELSE ' H2' END AS half_year,
    MAKE_DATE(EXTRACT(YEAR FROM week_start)::INT, CASE WHEN EXTRACT(MONTH FROM week_start) <= 6 OR time_key = '1992Q3-1' THEN 4 ELSE 10 END, 1) AS half_year_middle,
    RIGHT(time_key, 1)::INT AS period_key
FROM dim_week;

CREATE TABLE dim_product AS
SELECT p.category, p.upc, MAX(l.descrip) AS description, MAX(l.size) AS size,
    MAX(c.stores_selling) AS stores_selling, MAX(c.weeks_observed) AS weeks_observed,
    -- soft drinks split by pack, because the pack drives the result
    CASE
        WHEN p.category <> 'Soft Drinks' THEN p.category
        WHEN MAX(l.size) = '24/12O' THEN 'Drinks: 24 cans'
        WHEN MAX(l.size) = '12/12O' THEN 'Drinks: 12 cans'
        WHEN MAX(l.size) = '6/12OZ' THEN 'Drinks: 6 cans'
        WHEN MAX(l.size) = '2 LT'   THEN 'Drinks: 2 litre'
        ELSE 'Drinks: other sizes'
    END AS product_group
FROM (SELECT DISTINCT category, upc FROM fact_product) p
JOIN (
    SELECT category, upc, COUNT(DISTINCT store) AS stores_selling, COUNT(DISTINCT week) AS weeks_observed
    FROM promo_measures GROUP BY category, upc
) c ON c.category = p.category AND c.upc = p.upc
LEFT JOIN (
    SELECT 'Canned Seafood' AS category, * FROM raw_tuna_upc
    UNION ALL SELECT 'Laundry Detergents', * FROM raw_lnd_upc
    UNION ALL SELECT 'Soft Drinks', * FROM raw_sdr_upc
) l ON l.category = p.category AND l.upc::BIGINT = p.upc
GROUP BY p.category, p.upc;

