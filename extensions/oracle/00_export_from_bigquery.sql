-- 00: export a small sample from BigQuery so it fits in Oracle Live SQL.
-- Run each query in BigQuery, then Save results -> CSV into oracle/data/.
-- Live SQL is a shared free service: keep the sample at a few thousand rows.

-- a) order_items_sample.csv  (about 3,000 rows, both statuses we analyse)
SELECT oi.id, oi.product_id, oi.status, oi.sale_price,
       FORMAT_TIMESTAMP('%Y-%m-%d %H:%M:%S', oi.created_at) AS created_at
FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
WHERE oi.status IN ('Complete', 'Returned')
  AND MOD(ABS(FARM_FINGERPRINT(CAST(oi.id AS STRING))), 20) = 0   -- stable ~5% sample
LIMIT 3000;

-- b) products_sample.csv  (only the products used by the sample above)
SELECT p.id, p.category, p.department, p.cost, p.distribution_center_id
FROM `bigquery-public-data.thelook_ecommerce.products` AS p
WHERE p.id IN (
  SELECT oi.product_id
  FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
  WHERE oi.status IN ('Complete', 'Returned')
    AND MOD(ABS(FARM_FINGERPRINT(CAST(oi.id AS STRING))), 20) = 0
);

-- c) distribution_centers.csv  (10 rows)
SELECT id, name FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`;
