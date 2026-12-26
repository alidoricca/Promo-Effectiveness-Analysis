-- 05  Weekly results by store, category and promotion code, for Power BI

CREATE OR REPLACE VIEW public.v_store_weekly_pbi AS
SELECT
    store,
    BTRIM(week)::integer AS week_number,
    category,

    COALESCE(
        NULLIF(UPPER(BTRIM(sale)), ''),
        'Uncoded'
    ) AS sale_code,

    COUNT(*)::bigint AS record_count,

    ROUND(
        SUM(NULLIF(BTRIM(move), '')::numeric),
        2
    )::numeric(20,2) AS units_moved,

    ROUND(
        SUM(revenue),
        4
    )::numeric(20,4) AS total_revenue,

    ROUND(
        SUM(gross_profit),
        4
    )::numeric(20,4) AS total_gross_profit,

    ROUND(
        SUM(gross_profit) / NULLIF(SUM(revenue), 0),
        8
    )::numeric(20,8) AS gross_profit_margin

FROM public.v_sales_reporting

GROUP BY
    store,
    BTRIM(week)::integer,
    category,
    COALESCE(
        NULLIF(UPPER(BTRIM(sale)), ''),
        'Uncoded'
    );
