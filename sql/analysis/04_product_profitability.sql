-- 04  Profitability by product, with bonus buys (B) and price reductions (S) shown separately

CREATE OR REPLACE VIEW v_product_profitability AS
SELECT
    category,
    upc,
    MAX(descrip) AS product_description,
    MAX(size) AS product_size,
    COUNT(*) AS record_count,
    COUNT(DISTINCT store) AS stores_selling,
    COUNT(DISTINCT week) AS weeks_observed,
    SUM(NULLIF(BTRIM(move), '')::numeric) AS units_moved,
    SUM(revenue) AS total_revenue,
    SUM(gross_profit) AS total_gross_profit,
    SUM(gross_profit) / NULLIF(SUM(revenue), 0) AS gross_profit_margin,
    SUM(CASE WHEN UPPER(TRIM(sale)) = 'B' THEN revenue ELSE 0 END) AS bonus_buy_revenue,
    SUM(CASE WHEN UPPER(TRIM(sale)) = 'B' THEN gross_profit ELSE 0 END) AS bonus_buy_gross_profit,
    SUM(CASE WHEN UPPER(TRIM(sale)) = 'S' THEN revenue ELSE 0 END) AS price_reduction_revenue,
    SUM(CASE WHEN UPPER(TRIM(sale)) = 'S' THEN gross_profit ELSE 0 END) AS price_reduction_gross_profit,
    (
        SUM(CASE WHEN UPPER(TRIM(sale)) = 'B' THEN gross_profit ELSE 0 END)
        / NULLIF(SUM(CASE WHEN UPPER(TRIM(sale)) = 'B' THEN revenue ELSE 0 END), 0)
    ) AS bonus_buy_margin,
    (
        SUM(CASE WHEN UPPER(TRIM(sale)) = 'S' THEN gross_profit ELSE 0 END)
        / NULLIF(SUM(CASE WHEN UPPER(TRIM(sale)) = 'S' THEN revenue ELSE 0 END), 0)
    ) AS price_reduction_margin
FROM v_sales_reporting
GROUP BY category, upc;

-- The same view with rounded numbers, for Power BI
CREATE OR REPLACE VIEW v_product_profitability_pbi AS
SELECT
    category,
    upc,
    MAX(descrip) AS product_description,
    MAX(size) AS product_size,
    COUNT(*) AS record_count,
    COUNT(DISTINCT store) AS stores_selling,
    COUNT(DISTINCT week) AS weeks_observed,
    ROUND(SUM(NULLIF(BTRIM(move), '')::numeric), 2)::numeric(18,2) AS units_moved,
    ROUND(SUM(revenue), 2)::numeric(18,2) AS total_revenue,
    ROUND(SUM(gross_profit), 2)::numeric(18,2) AS total_gross_profit,
    ROUND(SUM(gross_profit) / NULLIF(SUM(revenue), 0), 6)::numeric(18,6) AS gross_profit_margin,
    ROUND(SUM(CASE WHEN UPPER(TRIM(sale)) = 'B' THEN revenue ELSE 0 END), 2)::numeric(18,2) AS bonus_buy_revenue,
    ROUND(SUM(CASE WHEN UPPER(TRIM(sale)) = 'B' THEN gross_profit ELSE 0 END), 2)::numeric(18,2) AS bonus_buy_gross_profit,
    ROUND(SUM(CASE WHEN UPPER(TRIM(sale)) = 'S' THEN revenue ELSE 0 END), 2)::numeric(18,2) AS price_reduction_revenue,
    ROUND(SUM(CASE WHEN UPPER(TRIM(sale)) = 'S' THEN gross_profit ELSE 0 END), 2)::numeric(18,2) AS price_reduction_gross_profit,
    ROUND(
        SUM(CASE WHEN UPPER(TRIM(sale)) = 'B' THEN gross_profit ELSE 0 END)
        / NULLIF(SUM(CASE WHEN UPPER(TRIM(sale)) = 'B' THEN revenue ELSE 0 END), 0),
        6
    )::numeric(18,6) AS bonus_buy_margin,
    ROUND(
        SUM(CASE WHEN UPPER(TRIM(sale)) = 'S' THEN gross_profit ELSE 0 END)
        / NULLIF(SUM(CASE WHEN UPPER(TRIM(sale)) = 'S' THEN revenue ELSE 0 END), 0),
        6
    )::numeric(18,6) AS price_reduction_margin
FROM v_sales_reporting
GROUP BY category, upc;
