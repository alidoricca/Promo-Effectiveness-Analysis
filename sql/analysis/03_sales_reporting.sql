-- 03  One reporting view for the three categories, with product names

CREATE OR REPLACE VIEW v_all_financials AS
SELECT
    'Canned Seafood' AS category,
    store, upc, week, sale, price, move, qty, profit, revenue, gross_profit
FROM v_tuna_financials

UNION ALL

SELECT
    'Soft Drinks' AS category,
    store, upc, week, sale, price, move, qty, profit, revenue, gross_profit
FROM v_sdr_financials
WHERE upc <> '179'

UNION ALL

SELECT
    'Laundry Detergents' AS category,
    store, upc, week, sale, price, move, qty, profit, revenue, gross_profit
FROM v_lnd_financials;

CREATE OR REPLACE VIEW v_sales_reporting AS
WITH product_lookup AS (
    SELECT 'Canned Seafood' AS category, upc, descrip, size FROM raw_tuna_upc
    UNION ALL
    SELECT 'Soft Drinks' AS category, upc, descrip, size FROM raw_sdr_upc
    UNION ALL
    SELECT 'Laundry Detergents' AS category, upc, descrip, size FROM raw_lnd_upc
)
SELECT
    f.category,
    f.store,
    f.upc,
    f.week,
    f.sale,
    f.price,
    f.move,
    f.qty,
    f.profit,
    f.revenue,
    f.gross_profit,
    p.descrip,
    p.size
FROM v_all_financials f
LEFT JOIN product_lookup p
    ON f.category = p.category
   AND f.upc = p.upc;
