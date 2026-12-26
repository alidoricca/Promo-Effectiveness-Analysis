-- 06  Checks that every view agrees with the one before it

-- A. Soft drinks: raw eligible records against the financial view
WITH raw_check AS (
    SELECT
        COUNT(*) AS records,
        SUM(move::numeric) AS units,
        SUM(price::numeric * move::numeric / qty::numeric) AS revenue,
        SUM(
            (price::numeric * move::numeric / qty::numeric)
            * (profit::numeric / 100)
        ) AS gross_profit
    FROM raw_sdr_movement
    WHERE TRIM(ok) = '1'
      AND price::numeric > 0
      AND qty::numeric > 0
      AND move::numeric >= 0
      AND upc <> '179'
),
view_check AS (
    SELECT
        COUNT(*) AS records,
        SUM(move::numeric) AS units,
        SUM(revenue) AS revenue,
        SUM(gross_profit) AS gross_profit
    FROM v_sdr_financials
)
SELECT
    'Raw eligible records' AS source,
    *
FROM raw_check

UNION ALL

SELECT
    'Financial view' AS source,
    *
FROM view_check;

-- B. Soft drinks view against the combined view (the combined view also holds the other two categories)
SELECT
    'v_sdr_financials' AS source,
    COUNT(*) AS records,
    SUM(revenue) AS revenue,
    SUM(gross_profit) AS gross_profit
FROM v_sdr_financials

UNION ALL

SELECT
    'v_all_financials' AS source,
    COUNT(*) AS records,
    SUM(revenue) AS revenue,
    SUM(gross_profit) AS gross_profit
FROM v_all_financials;

-- C. Combined view against the reporting view: joining product names must not add or drop records
SELECT
    'v_all_financials' AS source,
    COUNT(*) AS records,
    SUM(revenue) AS revenue,
    SUM(gross_profit) AS gross_profit
FROM v_all_financials

UNION ALL

SELECT
    'v_sales_reporting' AS source,
    COUNT(*) AS records,
    SUM(revenue) AS revenue,
    SUM(gross_profit) AS gross_profit
FROM v_sales_reporting;

-- D. Reporting view against the product view
SELECT
    'v_sales_reporting' AS source,
    COUNT(*) AS records,
    SUM(revenue) AS revenue,
    SUM(gross_profit) AS gross_profit
FROM v_sales_reporting

UNION ALL

SELECT
    'v_product_profitability' AS source,
    SUM(record_count) AS records,
    SUM(total_revenue) AS revenue,
    SUM(total_gross_profit) AS gross_profit
FROM v_product_profitability;

-- E. UPC 179 is gone from soft drinks (no rows expected)
SELECT *
FROM v_product_profitability
WHERE category = 'Soft Drinks'
  AND upc = '179';

-- F. Products and records by category
SELECT
    category,
    COUNT(*) AS product_count,
    SUM(record_count) AS total_records
FROM v_product_profitability
GROUP BY category
ORDER BY category;

-- G. Totals in the Power BI product view
SELECT
    COUNT(*) AS product_count,
    SUM(total_revenue) AS total_revenue,
    SUM(total_gross_profit) AS total_gross_profit
FROM public.v_product_profitability_pbi;

-- H. Weeks that are not numbers, and missing stores
SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(week), '') IS NOT NULL
          AND BTRIM(week) !~ '^[0-9]+$'
    ) AS nonnumeric_weeks,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(store), '') IS NULL
    ) AS missing_stores
FROM v_sales_reporting;

-- I. Totals in the store view
SELECT
    COUNT(*) AS aggregated_rows,
    COUNT(DISTINCT store) AS active_stores,
    COUNT(DISTINCT week_number) AS observed_weeks,
    SUM(record_count) AS total_records,
    SUM(total_revenue) AS total_revenue,
    SUM(total_gross_profit) AS total_gross_profit
FROM public.v_store_weekly_pbi;
