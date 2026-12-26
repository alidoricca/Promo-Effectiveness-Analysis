-- 02  Compare every promoted week with a normal week
--
-- A "normal week" for a product in a store is the average of its regular-price,
-- uncoded weeks within 8 weeks before or after. At least 4 such weeks are needed.
-- "Regular price" means at least 95% of the highest uncoded price in that window,
-- which keeps price cuts that nobody coded out of the comparison.
--
-- This compares like with like: same product, same store, same time of year.
-- It is still observational. It does not see brand switching or supplier payments.

DROP TABLE IF EXISTS promotion_lift;

CREATE TABLE promotion_lift AS
WITH priced AS (
    SELECT
        *,
        MAX(unit_price) FILTER (WHERE sale_code = 'Uncoded') OVER near_weeks AS regular_price
    FROM sales_clean
    WINDOW near_weeks AS (
        PARTITION BY category, store, upc
        ORDER BY week RANGE BETWEEN 8 PRECEDING AND 8 FOLLOWING
    )
),
flagged AS (
    SELECT
        *,
        (sale_code = 'Uncoded' AND unit_price >= 0.95 * regular_price) AS is_normal
    FROM priced
)
SELECT
    category, store, upc, week, sale_code, units, unit_price, revenue, gross_profit, is_normal,
    COUNT(*)          FILTER (WHERE is_normal) OVER near_weeks AS normal_weeks,
    AVG(units)        FILTER (WHERE is_normal) OVER near_weeks AS normal_units,
    AVG(revenue)      FILTER (WHERE is_normal) OVER near_weeks AS normal_revenue,
    AVG(gross_profit) FILTER (WHERE is_normal) OVER near_weeks AS normal_profit
FROM flagged
WINDOW near_weeks AS (
    PARTITION BY category, store, upc
    ORDER BY week RANGE BETWEEN 8 PRECEDING AND 8 FOLLOWING
);

ANALYZE promotion_lift;
