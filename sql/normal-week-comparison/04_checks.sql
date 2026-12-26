-- 04  Checks. Expected results are written beside each one.

\echo '1. Totals agree in every report table: 682,802,370.93 revenue and 79,872,371.53 gross profit (to the cent, give or take rounding)'
SELECT 'sales_clean' AS source, COUNT(*) AS row_count, ROUND(SUM(revenue)::NUMERIC, 2) AS revenue, ROUND(SUM(gross_profit)::NUMERIC, 2) AS gross_profit FROM sales_clean
UNION ALL SELECT 'fact_week', SUM(sales_rows), ROUND(SUM(revenue)::NUMERIC, 2), ROUND(SUM(gross_profit)::NUMERIC, 2) FROM fact_week
UNION ALL SELECT 'fact_store', NULL, ROUND(SUM(revenue)::NUMERIC, 2), ROUND(SUM(gross_profit)::NUMERIC, 2) FROM fact_store
UNION ALL SELECT 'fact_product', NULL, ROUND(SUM(revenue)::NUMERIC, 2), ROUND(SUM(gross_profit)::NUMERIC, 2) FROM fact_product;

\echo '2. UPC 179 is a blood glucose screening'
SELECT upc, descrip, size FROM raw_sdr_upc WHERE BTRIM(upc) = '179';

\echo '3. Weeks 230 and 232, and weeks 231 and 233, hold the same sales in all three categories'
SELECT a.category, a.week AS week_a, b.week AS week_b, COUNT(*) AS shared_rows,
       COUNT(*) FILTER (WHERE a.units = b.units AND a.revenue = b.revenue AND a.gross_profit = b.gross_profit AND a.sale_code = b.sale_code) AS identical_rows
FROM sales_clean a
JOIN sales_clean b USING (category, store, upc)
WHERE (a.week, b.week) IN ((229, 231), (230, 232), (231, 233), (232, 234))
GROUP BY 1, 2, 3 ORDER BY 1, 2;

\echo '4. Recorded cost during a promotion compared with the same item in a normal week'
\echo '   Soft drinks change sharply at week 149. The other two categories do not.'
SELECT category, CASE WHEN week < 149 THEN 'weeks 1-148' ELSE 'weeks 149-399' END AS period,
       ROUND((100 * (SUM(matched_revenue - matched_profit) / SUM(cost_at_normal) - 1))::NUMERIC, 1) AS cost_change_pct,
       ROUND((100 * (SUM(matched_revenue) / SUM(revenue_at_normal_price) - 1))::NUMERIC, 1) AS price_change_pct
FROM fact_week WHERE promo_key IN ('B', 'S', 'C')
GROUP BY 1, 2 ORDER BY 1, 2;

\echo '5. Sales in the normal-price week straight after a promotion, against a normal week (1.00 = no dip)'
WITH ordered AS (
    SELECT *, LAG(sale_code) OVER w AS previous_code, LAG(week) OVER w AS previous_week
    FROM promotion_lift
    WINDOW w AS (PARTITION BY category, store, upc ORDER BY week)
)
SELECT category, ROUND((SUM(units) / SUM(normal_units))::NUMERIC, 2) AS after_promotion
FROM ordered
WHERE is_normal AND normal_weeks >= 4 AND previous_week = week - 1 AND previous_code IN ('B', 'S', 'C')
GROUP BY category;
