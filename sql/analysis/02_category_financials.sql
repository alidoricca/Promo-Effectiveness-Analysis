-- 02  Revenue and gross profit for each category
-- price is for a bundle of qty items, so revenue = price * move / qty.
-- profit is a margin percentage, so gross profit = revenue * profit / 100.
-- Only records marked as valid (ok = 1) with a usable price and quantity are kept.

-- Canned Seafood
CREATE OR REPLACE VIEW v_tuna_financials AS
WITH tuna_revenue AS (
    SELECT
        store, upc, week, sale, price, move, qty, profit,
        price::numeric * move::numeric / qty::numeric AS revenue
    FROM raw_tuna_movement
    WHERE TRIM(ok) = '1'
      AND price::numeric > 0
      AND qty::numeric > 0
      AND move::numeric >= 0
),
tuna_financials AS (
    SELECT
        store, upc, week, sale, price, move, qty, profit, revenue,
        revenue * (profit::numeric / 100) AS gross_profit
    FROM tuna_revenue
)
SELECT
    store, upc, week, sale, price, move, qty, profit, revenue, gross_profit
FROM tuna_financials;

-- Soft Drinks (UPC 179 is a blood glucose screening, not a drink)
CREATE OR REPLACE VIEW v_sdr_financials AS
WITH sdr_revenue AS (
    SELECT
        store, upc, week, sale, price, move, qty, profit,
        price::numeric * move::numeric / qty::numeric AS revenue
    FROM raw_sdr_movement
    WHERE TRIM(ok) = '1'
      AND price::numeric > 0
      AND qty::numeric > 0
      AND move::numeric >= 0
      AND upc <> '179'
),
sdr_financials AS (
    SELECT
        store, upc, week, sale, price, move, qty, profit, revenue,
        revenue * (profit::numeric / 100) AS gross_profit
    FROM sdr_revenue
)
SELECT
    store, upc, week, sale, price, move, qty, profit, revenue, gross_profit
FROM sdr_financials;

-- Laundry Detergents
CREATE OR REPLACE VIEW v_lnd_financials AS
WITH lnd_revenue AS (
    SELECT
        store, upc, week, qty, sale, price, move, profit,
        price::numeric * move::numeric / qty::numeric AS revenue
    FROM raw_lnd_movement
    WHERE TRIM(ok) = '1'
      AND price::numeric > 0
      AND qty::numeric > 0
      AND move::numeric >= 0
),
lnd_financials AS (
    SELECT
        store, upc, week, qty, sale, price, move, profit, revenue,
        revenue * (profit::numeric / 100) AS gross_profit
    FROM lnd_revenue
)
SELECT
    store, upc, week, qty, sale, price, move, profit, revenue, gross_profit
FROM lnd_financials;
