-- =============================================================================
-- Repeated-week investigation — Soft Drinks unmatched raw rows
-- README next steps 1–2
--
-- Context (already established):
--   Filtered financial subset: 230↔232 nearly identical (5 one-sided keys);
--                              231↔233 identical.
--   Complete raw weeks (no financial filters):
--     230 → 232 : 21 unmatched
--     232 → 230 : 1,035 unmatched
--     231 → 233 : 21 unmatched
--     233 → 231 : 1,035 unmatched
--
-- Goal:
--   1) Profile unmatched raw rows by eligibility condition (overlapping OK).
--   2) Inspect the actual unmatched records field-by-field.
--
-- Do NOT delete, deduplicate, or shift week records based on these results.
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 0) Helper: raw Soft Drinks rows for the week pairs of interest
--    Adjust selected columns if your raw_sdr_movement schema differs.
-- -----------------------------------------------------------------------------
-- Expected comparison grain (all fields EXCEPT week):
--   store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
-- Add any other non-week columns that were included in the Stage 5 EXCEPT ALL.


-- =============================================================================
-- 1) PROFILE unmatched raw rows by eligibility condition
--    Categories can OVERLAP — a row can fail multiple checks.
-- =============================================================================

-- 1A. Unmatched rows in week 230 that are not present in week 232 (excl. week)
WITH week_a AS (
    SELECT
        store,
        upc,
        ok,
        price,
        qty,
        move,
        profit,
        sale,
        price_hex,
        profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 230
),
week_b AS (
    SELECT
        store,
        upc,
        ok,
        price,
        qty,
        move,
        profit,
        sale,
        price_hex,
        profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 232
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
)
SELECT
    '230 not in 232' AS comparison,
    COUNT(*) AS unmatched_rows,

    -- Individual eligibility failures (may overlap)
    COUNT(*) FILTER (
        WHERE TRIM(ok) IS DISTINCT FROM '1'
    ) AS fail_ok_not_1,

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
        WHERE BTRIM(upc::TEXT) = '179'
    ) AS fail_upc_179,

    -- Would pass ALL financial-view filters
    COUNT(*) FILTER (
        WHERE TRIM(ok) = '1'
          AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
          AND BTRIM(upc::TEXT) <> '179'
    ) AS would_pass_all_filters,

    -- Fail at least one filter
    COUNT(*) FILTER (
        WHERE NOT (
            TRIM(ok) = '1'
            AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
            AND BTRIM(upc::TEXT) <> '179'
        )
    ) AS fail_any_filter
FROM unmatched;


-- 1B. Unmatched rows in week 232 that are not present in week 230
WITH week_a AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 232
),
week_b AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 230
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
)
SELECT
    '232 not in 230' AS comparison,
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
    COUNT(*) FILTER (WHERE BTRIM(upc::TEXT) = '179') AS fail_upc_179,
    COUNT(*) FILTER (
        WHERE TRIM(ok) = '1'
          AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
          AND BTRIM(upc::TEXT) <> '179'
    ) AS would_pass_all_filters,
    COUNT(*) FILTER (
        WHERE NOT (
            TRIM(ok) = '1'
            AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
            AND BTRIM(upc::TEXT) <> '179'
        )
    ) AS fail_any_filter
FROM unmatched;


-- 1C. Unmatched rows in week 231 that are not present in week 233
WITH week_a AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 231
),
week_b AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 233
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
)
SELECT
    '231 not in 233' AS comparison,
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
    COUNT(*) FILTER (WHERE BTRIM(upc::TEXT) = '179') AS fail_upc_179,
    COUNT(*) FILTER (
        WHERE TRIM(ok) = '1'
          AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
          AND BTRIM(upc::TEXT) <> '179'
    ) AS would_pass_all_filters,
    COUNT(*) FILTER (
        WHERE NOT (
            TRIM(ok) = '1'
            AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
            AND BTRIM(upc::TEXT) <> '179'
        )
    ) AS fail_any_filter
FROM unmatched;


-- 1D. Unmatched rows in week 233 that are not present in week 231
WITH week_a AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 233
),
week_b AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 231
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
)
SELECT
    '233 not in 231' AS comparison,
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
    COUNT(*) FILTER (WHERE BTRIM(upc::TEXT) = '179') AS fail_upc_179,
    COUNT(*) FILTER (
        WHERE TRIM(ok) = '1'
          AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
          AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
          AND BTRIM(upc::TEXT) <> '179'
    ) AS would_pass_all_filters,
    COUNT(*) FILTER (
        WHERE NOT (
            TRIM(ok) = '1'
            AND NULLIF(BTRIM(price::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(qty::TEXT), '')::NUMERIC > 0
            AND NULLIF(BTRIM(move::TEXT), '')::NUMERIC >= 0
            AND BTRIM(upc::TEXT) <> '179'
        )
    ) AS fail_any_filter
FROM unmatched;


-- =============================================================================
-- 1E. Combined eligibility failure MATRIX (overlap-aware)
--     Run once per comparison by changing week_from / week_to below.
--     Shows how failure reasons co-occur.
-- =============================================================================
WITH params AS (
    SELECT 232 AS week_from, 230 AS week_to  -- <-- change pair as needed
),
week_a AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement, params
    WHERE week::INTEGER = params.week_from
),
week_b AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement, params
    WHERE week::INTEGER = params.week_to
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
),
flagged AS (
    SELECT
        *,
        (TRIM(ok) IS DISTINCT FROM '1') AS f_ok,
        (
            NULLIF(BTRIM(price::TEXT), '')::NUMERIC IS NULL
            OR NULLIF(BTRIM(price::TEXT), '')::NUMERIC <= 0
        ) AS f_price,
        (
            NULLIF(BTRIM(qty::TEXT), '')::NUMERIC IS NULL
            OR NULLIF(BTRIM(qty::TEXT), '')::NUMERIC <= 0
        ) AS f_qty,
        (
            NULLIF(BTRIM(move::TEXT), '')::NUMERIC IS NULL
            OR NULLIF(BTRIM(move::TEXT), '')::NUMERIC < 0
        ) AS f_move,
        (BTRIM(upc::TEXT) = '179') AS f_upc179
    FROM unmatched
)
SELECT
    f_ok,
    f_price,
    f_qty,
    f_move,
    f_upc179,
    COUNT(*) AS row_count
FROM flagged
GROUP BY f_ok, f_price, f_qty, f_move, f_upc179
ORDER BY row_count DESC;


-- =============================================================================
-- 2) INSPECT actual unmatched raw records
-- =============================================================================

-- 2A. Detail list — 230 not in 232 (expect ~21 rows; manageable to review)
WITH week_a AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 230
),
week_b AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 232
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
)
SELECT
    230 AS week_source,
    store,
    upc,
    ok,
    move,
    qty,
    price,
    profit,
    sale,
    price_hex,
    profit_hex,
    CASE WHEN TRIM(ok) IS DISTINCT FROM '1' THEN 'Y' ELSE 'N' END AS fail_ok,
    CASE
        WHEN NULLIF(BTRIM(price::TEXT), '')::NUMERIC IS NULL
          OR NULLIF(BTRIM(price::TEXT), '')::NUMERIC <= 0
        THEN 'Y' ELSE 'N'
    END AS fail_price,
    CASE
        WHEN NULLIF(BTRIM(qty::TEXT), '')::NUMERIC IS NULL
          OR NULLIF(BTRIM(qty::TEXT), '')::NUMERIC <= 0
        THEN 'Y' ELSE 'N'
    END AS fail_qty,
    CASE
        WHEN NULLIF(BTRIM(move::TEXT), '')::NUMERIC IS NULL
          OR NULLIF(BTRIM(move::TEXT), '')::NUMERIC < 0
        THEN 'Y' ELSE 'N'
    END AS fail_move,
    CASE WHEN BTRIM(upc::TEXT) = '179' THEN 'Y' ELSE 'N' END AS fail_upc179
FROM unmatched
ORDER BY store, upc;


-- 2B. Detail list — 231 not in 233 (expect ~21 rows)
WITH week_a AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 231
),
week_b AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 233
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
)
SELECT
    231 AS week_source,
    store,
    upc,
    ok,
    move,
    qty,
    price,
    profit,
    sale,
    price_hex,
    profit_hex,
    CASE WHEN TRIM(ok) IS DISTINCT FROM '1' THEN 'Y' ELSE 'N' END AS fail_ok,
    CASE
        WHEN NULLIF(BTRIM(price::TEXT), '')::NUMERIC IS NULL
          OR NULLIF(BTRIM(price::TEXT), '')::NUMERIC <= 0
        THEN 'Y' ELSE 'N'
    END AS fail_price,
    CASE
        WHEN NULLIF(BTRIM(qty::TEXT), '')::NUMERIC IS NULL
          OR NULLIF(BTRIM(qty::TEXT), '')::NUMERIC <= 0
        THEN 'Y' ELSE 'N'
    END AS fail_qty,
    CASE
        WHEN NULLIF(BTRIM(move::TEXT), '')::NUMERIC IS NULL
          OR NULLIF(BTRIM(move::TEXT), '')::NUMERIC < 0
        THEN 'Y' ELSE 'N'
    END AS fail_move,
    CASE WHEN BTRIM(upc::TEXT) = '179' THEN 'Y' ELSE 'N' END AS fail_upc179
FROM unmatched
ORDER BY store, upc;


-- 2C. Summary sample for the LARGE reverse side (232 not in 230 / 233 not in 231)
--     First: sale-code / ok / price-bucket distribution (~1,035 rows each)
WITH week_a AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 232
),
week_b AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 230
),
unmatched AS (
    SELECT * FROM week_a
    EXCEPT ALL
    SELECT * FROM week_b
)
SELECT
    COALESCE(NULLIF(BTRIM(sale::TEXT), ''), '(blank)') AS sale_code,
    TRIM(ok) AS ok_value,
    COUNT(*) AS rows,
    COUNT(DISTINCT store) AS stores,
    COUNT(DISTINCT upc) AS products,
    ROUND(AVG(NULLIF(BTRIM(price::TEXT), '')::NUMERIC), 4) AS avg_price,
    ROUND(AVG(NULLIF(BTRIM(profit::TEXT), '')::NUMERIC), 4) AS avg_profit_pct
FROM unmatched
GROUP BY 1, 2
ORDER BY rows DESC;


-- 2D. Check whether unmatched rows differ ONLY on hex fields
--     Hypothesis from README: EXCEPT ALL treats price_hex / profit_hex as
--     differences even when business fields match.
WITH week_a AS (
    SELECT *
    FROM raw_sdr_movement
    WHERE week::INTEGER = 232
),
week_b AS (
    SELECT *
    FROM raw_sdr_movement
    WHERE week::INTEGER = 230
),
-- Business-key match ignoring hex
biz_a AS (
    SELECT store, upc, ok, price, qty, move, profit, sale
    FROM week_a
),
biz_b AS (
    SELECT store, upc, ok, price, qty, move, profit, sale
    FROM week_b
),
unmatched_full AS (
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM week_a
    EXCEPT ALL
    SELECT store, upc, ok, price, qty, move, profit, sale, price_hex, profit_hex
    FROM week_b
),
unmatched_biz AS (
    SELECT * FROM biz_a
    EXCEPT ALL
    SELECT * FROM biz_b
)
SELECT
    (SELECT COUNT(*) FROM unmatched_full) AS unmatched_including_hex,
    (SELECT COUNT(*) FROM unmatched_biz) AS unmatched_business_fields_only,
    (SELECT COUNT(*) FROM unmatched_full)
      - (SELECT COUNT(*) FROM unmatched_biz) AS attributable_to_hex_or_extra_cols;


-- 2E. Spot-check: rows that match on business fields but differ on hex
--     (run after 2D if hex gap is large)
WITH a AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale,
        price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 232
),
b AS (
    SELECT
        store, upc, ok, price, qty, move, profit, sale,
        price_hex, profit_hex
    FROM raw_sdr_movement
    WHERE week::INTEGER = 230
)
SELECT
    a.store,
    a.upc,
    a.ok,
    a.price,
    a.qty,
    a.move,
    a.profit,
    a.sale,
    a.price_hex AS price_hex_232,
    b.price_hex AS price_hex_230,
    a.profit_hex AS profit_hex_232,
    b.profit_hex AS profit_hex_230
FROM a
JOIN b
  ON a.store = b.store
 AND a.upc = b.upc
 AND a.ok IS NOT DISTINCT FROM b.ok
 AND a.price IS NOT DISTINCT FROM b.price
 AND a.qty IS NOT DISTINCT FROM b.qty
 AND a.move IS NOT DISTINCT FROM b.move
 AND a.profit IS NOT DISTINCT FROM b.profit
 AND a.sale IS NOT DISTINCT FROM b.sale
WHERE a.price_hex IS DISTINCT FROM b.price_hex
   OR a.profit_hex IS DISTINCT FROM b.profit_hex
LIMIT 50;


-- =============================================================================
-- How to use results
-- =============================================================================
-- 1. Run 1A–1D. Confirm unmatched_rows ≈ 21 / 1035 / 21 / 1035.
-- 2. Check whether would_pass_all_filters is near 0 or 5 (the known filtered gap).
-- 3. Run 1E on the large side (232→230) to see overlapping failure patterns.
-- 4. Review 2A/2B detail (~21 rows each).
-- 5. Run 2C–2E to see if the ~1,035 gap is eligibility-driven, hex-driven, or both.
-- 6. Paste counts back here; next README step is the same raw comparison for
--    raw_tuna_movement and raw_lnd_movement.
-- =============================================================================
