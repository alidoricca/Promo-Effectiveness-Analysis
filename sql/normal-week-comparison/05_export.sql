-- 05  Export the report tables as CSV files (run psql from the folder that holds data/)
\copy (SELECT * FROM fact_week ORDER BY 1, 2, 3) TO 'data/fact_week.csv' CSV HEADER
\copy (SELECT * FROM fact_store ORDER BY 1, 2, 3, 4) TO 'data/fact_store.csv' CSV HEADER
\copy (SELECT * FROM fact_product ORDER BY 1, 2, 3, 4) TO 'data/fact_product.csv' CSV HEADER
\copy (SELECT * FROM store_weeks ORDER BY 1, 2) TO 'data/store_weeks.csv' CSV HEADER
\copy (SELECT * FROM dim_week ORDER BY 1) TO 'data/dim_week.csv' CSV HEADER
\copy (SELECT * FROM dim_time ORDER BY 1) TO 'data/dim_time.csv' CSV HEADER
\copy (SELECT * FROM dim_product ORDER BY 1, 2) TO 'data/dim_product.csv' CSV HEADER
