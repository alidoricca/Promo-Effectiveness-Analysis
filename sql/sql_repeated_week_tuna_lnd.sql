-- =============================================================================
-- Repeated-week investigation — Canned Seafood (tuna) & Laundry Detergents (lnd)
-- README next step 3
--
-- Soft Drinks already established week pairs:
--   230 vs 232, 231 vs 233
--
-- Goal:
--   A) Check whether the SAME week pairs show identical/near-identical
--      filtered financial subsets in tuna and lnd.
--   B) Compare complete raw weeks (no financial filters).
--   C) If raw gaps exist, profile them by eligibility (same logic as Soft Drinks).
--
-- Note: Soft Drinks excludes upc = '179'. Tuna/lnd do NOT use that exclusion
--       in the documented financial views — do not apply it here.
--
-- Do NOT delete, deduplicate, or shift week records based on these results.
-- =============================================================================


-- =============================================================================
-- A) FILTERED financial-subset comparison (store, upc, sale grain)
--    Matches README Stage 2 style: shared keys, exact metric matches.
-- =============================================================================

-- A1. Canned Seafood — week pair summary (230 vs 232)
WITH base AS (
    SELECT
        week::INTEGER AS week,
        store,
        upc,
        COALESCE(NULLIF(BTRIM(sale::TEXT), ''), '(blank)') AS sale_class,
        COUNT(*) AS row_count,
        SUM(NULLIF(BTRIM(move::TEXT), '')::NUMERIC) AS units_moved,
        SUM(revenue) AS revenue,
        SUM(gross_profit) AS gross_profit
    FROM v_tuna_financials
    WHERE week::INTEGER IN (230, 232)
    GROUP BY 1, 2, 3, 4
),
w230 AS (
    SELECT * FROM base WHERE week = 230
),
w232 AS (
    SELECT * FROM base WHERE week = 232
),
shared AS (
    SELECT
        a.store,
        a.upc,
        a.sale_class,
        a.row_count AS rows_230,
        b.row_count AS rows_232,
        a.units_moved AS units_230,
        b.units_moved AS units_232,
        a.revenue AS rev_230,
        b.revenue AS rev_232,
        a.gross_profit AS gp_230,
        b.gross_profit AS gp_232
    FROM w230 a
    INNER JOIN w232 b
      ON a.store = b.store
     AND a.upc = b.upc
     AND a.sale_class = b.sale_class
)
SELECT
    'tuna 230 vs 232' AS comparison,
    (SELECT COUNT(*) FROM shared) AS shared_keys,
    (SELECT COUNT(*) FROM shared
     WHERE rows_230 = rows_232
       AND units_230 IS NOT DISTINCT FROM units_232
       AND rev_230 IS NOT DISTINCT FROM rev_232
       AND gp_230 IS NOT DISTINCT FROM gp_232) AS exact_metric_matches,
    (SELECT COUNT(*) FROM shared
     WHERE NOT (
         rows_230 = rows_232
         AND units_230 IS NOT DISTINCT FROM units_232
         AND rev_230 IS NOT DISTINCT FROM rev_232
         AND gp_230 IS NOT DISTINCT FROM gp_232
     )) AS different_metric_matches,
    (SELECT COUNT(*) FROM w230 a
     WHERE NOT EXISTS (
         SELECT 1 FROM w232 b
         WHERE a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
     )) AS keys_only_in_230,
    (SELECT COUNT(*) FROM w232 b
     WHERE NOT EXISTS (
         SELECT 1 FROM w230 a
         WHERE a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
     )) AS keys_only_in_232;


-- A2. Canned Seafood — 231 vs 233
WITH base AS (
    SELECT
        week::INTEGER AS week,
        store,
        upc,
        COALESCE(NULLIF(BTRIM(sale::TEXT), ''), '(blank)') AS sale_class,
        COUNT(*) AS row_count,
        SUM(NULLIF(BTRIM(move::TEXT), '')::NUMERIC) AS units_moved,
        SUM(revenue) AS revenue,
        SUM(gross_profit) AS gross_profit
    FROM v_tuna_financials
    WHERE week::INTEGER IN (231, 233)
    GROUP BY 1, 2, 3, 4
),
w231 AS (SELECT * FROM base WHERE week = 231),
w233 AS (SELECT * FROM base WHERE week = 233),
shared AS (
    SELECT
        a.store, a.upc, a.sale_class,
        a.row_count AS rows_231, b.row_count AS rows_233,
        a.units_moved AS units_231, b.units_moved AS units_233,
        a.revenue AS rev_231, b.revenue AS rev_233,
        a.gross_profit AS gp_231, b.gross_profit AS gp_233
    FROM w231 a
    INNER JOIN w233 b
      ON a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
)
SELECT
    'tuna 231 vs 233' AS comparison,
    (SELECT COUNT(*) FROM shared) AS shared_keys,
    (SELECT COUNT(*) FROM shared
     WHERE rows_231 = rows_233
       AND units_231 IS NOT DISTINCT FROM units_233
       AND rev_231 IS NOT DISTINCT FROM rev_233
       AND gp_231 IS NOT DISTINCT FROM gp_233) AS exact_metric_matches,
    (SELECT COUNT(*) FROM shared
     WHERE NOT (
         rows_231 = rows_233
         AND units_231 IS NOT DISTINCT FROM units_233
         AND rev_231 IS NOT DISTINCT FROM rev_233
         AND gp_231 IS NOT DISTINCT FROM gp_233
     )) AS different_metric_matches,
    (SELECT COUNT(*) FROM w231 a
     WHERE NOT EXISTS (
         SELECT 1 FROM w233 b
         WHERE a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
     )) AS keys_only_in_231,
    (SELECT COUNT(*) FROM w233 b
     WHERE NOT EXISTS (
         SELECT 1 FROM w231 a
         WHERE a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
     )) AS keys_only_in_233;


-- A3. Laundry Detergents — 230 vs 232
WITH base AS (
    SELECT
        week::INTEGER AS week,
        store,
        upc,
        COALESCE(NULLIF(BTRIM(sale::TEXT), ''), '(blank)') AS sale_class,
        COUNT(*) AS row_count,
        SUM(NULLIF(BTRIM(move::TEXT), '')::NUMERIC) AS units_moved,
        SUM(revenue) AS revenue,
        SUM(gross_profit) AS gross_profit
    FROM v_lnd_financials
    WHERE week::INTEGER IN (230, 232)
    GROUP BY 1, 2, 3, 4
),
w230 AS (SELECT * FROM base WHERE week = 230),
w232 AS (SELECT * FROM base WHERE week = 232),
shared AS (
    SELECT
        a.store, a.upc, a.sale_class,
        a.row_count AS rows_230, b.row_count AS rows_232,
        a.units_moved AS units_230, b.units_moved AS units_232,
        a.revenue AS rev_230, b.revenue AS rev_232,
        a.gross_profit AS gp_230, b.gross_profit AS gp_232
    FROM w230 a
    INNER JOIN w232 b
      ON a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
)
SELECT
    'lnd 230 vs 232' AS comparison,
    (SELECT COUNT(*) FROM shared) AS shared_keys,
    (SELECT COUNT(*) FROM shared
     WHERE rows_230 = rows_232
       AND units_230 IS NOT DISTINCT FROM units_232
       AND rev_230 IS NOT DISTINCT FROM rev_232
       AND gp_230 IS NOT DISTINCT FROM gp_232) AS exact_metric_matches,
    (SELECT COUNT(*) FROM shared
     WHERE NOT (
         rows_230 = rows_232
         AND units_230 IS NOT DISTINCT FROM units_232
         AND rev_230 IS NOT DISTINCT FROM rev_232
         AND gp_230 IS NOT DISTINCT FROM gp_232
     )) AS different_metric_matches,
    (SELECT COUNT(*) FROM w230 a
     WHERE NOT EXISTS (
         SELECT 1 FROM w232 b
         WHERE a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
     )) AS keys_only_in_230,
    (SELECT COUNT(*) FROM w232 b
     WHERE NOT EXISTS (
         SELECT 1 FROM w230 a
         WHERE a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
     )) AS keys_only_in_232;


-- A4. Laundry Detergents — 231 vs 233
WITH base AS (
    SELECT
        week::INTEGER AS week,
        store,
        upc,
        COALESCE(NULLIF(BTRIM(sale::TEXT), ''), '(blank)') AS sale_class,
        COUNT(*) AS row_count,
        SUM(NULLIF(BTRIM(move::TEXT), '')::NUMERIC) AS units_moved,
        SUM(revenue) AS revenue,
        SUM(gross_profit) AS gross_profit
    FROM v_lnd_financials
    WHERE week::INTEGER IN (231, 233)
    GROUP BY 1, 2, 3, 4
),
w231 AS (SELECT * FROM base WHERE week = 231),
w233 AS (SELECT * FROM base WHERE week = 233),
shared AS (
    SELECT
        a.store, a.upc, a.sale_class,
        a.row_count AS rows_231, b.row_count AS rows_233,
        a.units_moved AS units_231, b.units_moved AS units_233,
        a.revenue AS rev_231, b.revenue AS rev_233,
        a.gross_profit AS gp_231, b.gross_profit AS gp_233
    FROM w231 a
    INNER JOIN w233 b
      ON a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
)
SELECT
    'lnd 231 vs 233' AS comparison,
    (SELECT COUNT(*) FROM shared) AS shared_keys,
    (SELECT COUNT(*) FROM shared
     WHERE rows_231 = rows_233
       AND units_231 IS NOT DISTINCT FROM units_233
       AND rev_231 IS NOT DISTINCT FROM rev_233
       AND gp_231 IS NOT DISTINCT FROM gp_233) AS exact_metric_matches,
    (SELECT COUNT(*) FROM shared
     WHERE NOT (
         rows_231 = rows_233
         AND units_231 IS NOT DISTINCT FROM units_233
         AND rev_231 IS NOT DISTINCT FROM rev_233
         AND gp_231 IS NOT DISTINCT FROM gp_233
     )) AS different_metric_matches,
    (SELECT COUNT(*) FROM w231 a
     WHERE NOT EXISTS (
         SELECT 1 FROM w233 b
         WHERE a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
     )) AS keys_only_in_231,
    (SELECT COUNT(*) FROM w233 b
     WHERE NOT EXISTS (
         SELECT 1 FROM w231 a
         WHERE a.store = b.store AND a.upc = b.upc AND a.sale_class = b.sale_class
     )) AS keys_only_in_233;


-- =============================================================================
-- B) FILTERED row-level EXCEPT ALL (reporting fields, week excluded)
--    Same idea as Soft Drinks Stage 3/4.
-- =============================================================================

-- B1. tuna filtered: 230 → 232 and 232 → 230
SELECT 'tuna filtered 230 not in 232' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_tuna_financials WHERE week::INTEGER = 230
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_tuna_financials WHERE week::INTEGER = 232
) x;

SELECT 'tuna filtered 232 not in 230' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_tuna_financials WHERE week::INTEGER = 232
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_tuna_financials WHERE week::INTEGER = 230
) x;

SELECT 'tuna filtered 231 not in 233' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_tuna_financials WHERE week::INTEGER = 231
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_tuna_financials WHERE week::INTEGER = 233
) x;

SELECT 'tuna filtered 233 not in 231' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_tuna_financials WHERE week::INTEGER = 233
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_tuna_financials WHERE week::INTEGER = 231
) x;


-- B2. lnd filtered
SELECT 'lnd filtered 230 not in 232' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_lnd_financials WHERE week::INTEGER = 230
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_lnd_financials WHERE week::INTEGER = 232
) x;

SELECT 'lnd filtered 232 not in 230' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_lnd_financials WHERE week::INTEGER = 232
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_lnd_financials WHERE week::INTEGER = 230
) x;

SELECT 'lnd filtered 231 not in 233' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_lnd_financials WHERE week::INTEGER = 231
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_lnd_financials WHERE week::INTEGER = 233
) x;

SELECT 'lnd filtered 233 not in 231' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_lnd_financials WHERE week::INTEGER = 233
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, revenue, gross_profit
    FROM v_lnd_financials WHERE week::INTEGER = 231
) x;


-- =============================================================================
-- C) COMPLETE raw-week EXCEPT ALL (no financial filters)
--     Soft Drinks used: store, upc, ok, price, qty, move, profit, sale,
--                       price_hex, profit_hex
-- =============================================================================

-- C1. tuna raw
SELECT 'tuna raw 230 not in 232' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 230
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 232
) x;

SELECT 'tuna raw 232 not in 230' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 232
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 230
) x;

SELECT 'tuna raw 231 not in 233' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 231
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 233
) x;

SELECT 'tuna raw 233 not in 231' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 233
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 231
) x;


-- C2. lnd raw
SELECT 'lnd raw 230 not in 232' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_lnd_movement WHERE week::INTEGER = 230
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_lnd_movement WHERE week::INTEGER = 232
) x;

SELECT 'lnd raw 232 not in 230' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_lnd_movement WHERE week::INTEGER = 232
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_lnd_movement WHERE week::INTEGER = 230
) x;

SELECT 'lnd raw 231 not in 233' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_lnd_movement WHERE week::INTEGER = 231
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_lnd_movement WHERE week::INTEGER = 233
) x;

SELECT 'lnd raw 233 not in 231' AS comparison, COUNT(*) AS unmatched_rows
FROM (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_lnd_movement WHERE week::INTEGER = 233
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_lnd_movement WHERE week::INTEGER = 231
) x;


-- =============================================================================
-- D) If raw gaps are large: eligibility profile (NO upc 179 for tuna/lnd)
--     Change table_name / week_from / week_to as needed.
-- =============================================================================
WITH params AS (
    SELECT
        'raw_tuna_movement'::TEXT AS src,  -- or raw_lnd_movement
        232 AS week_from,
        230 AS week_to
),
week_a AS (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement, params   -- <-- change table if profiling lnd
    WHERE week::INTEGER = params.week_from
),
week_b AS (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement, params   -- <-- change table if profiling lnd
    WHERE week::INTEGER = params.week_to
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
)
SELECT
    (SELECT src || ' ' || week_from || ' not in ' || week_to FROM params) AS comparison,
    COUNT(*) AS unmatched_rows,
    COUNT(*) FILTER (WHERE TRIM(ok) IS DISTINCT FROM '1') AS fail_ok_not_1,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(price::TEXT), '')::NUMERIC IS NULL
           OR NULLIF(BTRIM(price::TEXT), '')::NUMERIC <= 0
    ) AS fail_price_not_positive,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(qty::TEXT), '')::NUMERIC IS NULL
           OR NULLIF(BTRIM(qty::TEXT), '')::NUMERIC <= 0
    ) AS fail_qty_not_positive,
    COUNT(*) FILTER (
        WHERE NULLIF(BTRIM(move::TEXT), '')::NUMERIC IS NULL
           OR NULLIF(BTRIM(move::TEXT), '')::NUMERIC < 0
    ) AS fail_move_negative_or_null,
    COUNT(*) FILTER (
        WHERE TRIM(ok) = '1'
          AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
    ) AS would_pass_all_filters,
    COUNT(*) FILTER (
        WHERE NOT (
            TRIM(ok) = '1'
            AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
        )
    ) AS fail_any_filter
FROM unmatched;


-- =============================================================================
-- E) Hex vs business-field gap check (optional, after C shows large unmatched)
-- =============================================================================
WITH unmatched_full AS (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 232
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_tuna_movement WHERE week::INTEGER = 230
),
unmatched_biz AS (
    SELECT store, upc, ok, price, qty, move, profit, sale
    FROM raw_tuna_movement WHERE week::INTEGER = 232
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale
    FROM raw_tuna_movement WHERE week::INTEGER = 230
)
SELECT
    'tuna 232 not in 230' AS comparison,
    (SELECT COUNT(*) FROM unmatched_full) AS unmatched_including_hex,
    (SELECT COUNT(*) FROM unmatched_biz) AS unmatched_business_fields_only,
    (SELECT COUNT(*) FROM unmatched_full)
      - (SELECT COUNT(*) FROM unmatched_biz) AS attributable_to_hex_or_extra_cols;


-- =============================================================================
-- How to interpret
-- =============================================================================
-- Soft Drinks pattern to compare against:
--   Filtered: nearly identical (5 one-sided keys on 230/232; 0 on 231/233)
--   Raw:      ~21 one way, ~1035 the other
--
-- Possible tuna/lnd outcomes:
--   1) Same pattern → issue is broader than Soft Drinks (likely shared source/import)
--   2) Filtered identical, raw different → same Soft Drinks story
--   3) Filtered already different → week-pair duplication is Soft Drinks-specific
--      (or weaker in tuna/lnd)
--
-- Paste A1–A4 + B + C counts back here before deciding on D/E deep dives.
-- =============================================================================
