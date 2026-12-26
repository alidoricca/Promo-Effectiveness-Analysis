-- 01  One clean sales table for the three categories
-- Grain: one row per category, store, product and week.
--
-- Rules, from the Dominick's data manual:
--   * OK = 1 only. OK = 0 marks weeks the data owner calls suspect.
--   * PRICE is the price of a bundle of QTY items, and MOVE counts single items,
--     so revenue = price * move / qty.
--   * PROFIT is the gross margin in percent, based on average acquisition cost.
--   * SALE: B = bonus buy, C = coupon, S = price reduction. Blank does not prove
--     that nothing was on promotion. G, L and M are not in the manual.
--   * UPC 179 in the soft drinks file is a blood glucose screening, not a drink.

DROP TABLE IF EXISTS sales_clean CASCADE;

CREATE TABLE sales_clean AS
WITH raw_rows AS (
    SELECT 'Canned Seafood' AS category, * FROM raw_tuna_movement
    UNION ALL
    SELECT 'Laundry Detergents', * FROM raw_lnd_movement
    UNION ALL
    SELECT 'Soft Drinks', * FROM raw_sdr_movement WHERE BTRIM(upc) <> '179'
)
SELECT
    category,
    store::INT                                        AS store,
    upc::BIGINT                                       AS upc,
    week::INT                                         AS week,
    COALESCE(NULLIF(BTRIM(sale), ''), 'Uncoded')      AS sale_code,
    move::FLOAT8                                      AS units,
    price::FLOAT8 / qty::FLOAT8                       AS unit_price,
    price::FLOAT8 * move::FLOAT8 / qty::FLOAT8        AS revenue,
    price::FLOAT8 * move::FLOAT8 / qty::FLOAT8
        * profit::FLOAT8 / 100                        AS gross_profit
FROM raw_rows
WHERE BTRIM(ok) = '1'
  AND price::FLOAT8 > 0
  AND qty::FLOAT8 > 0
  AND move::FLOAT8 > 0;

ANALYZE sales_clean;
