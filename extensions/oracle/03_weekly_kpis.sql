-- 03 (Oracle): weekly KPI table, same logic as sql/04_weekly_kpis.sql.
-- Export the result as CSV (oracle/data/weekly_kpis_oracle.csv) and load it into Spotfire.
-- BigQuery -> Oracle changes:
--   DATE_TRUNC(DATE(x), WEEK(MONDAY))           -> TRUNC(x, 'IW')   (ISO week, starts Monday)
--   TIMESTAMP_SUB(CURRENT_TIMESTAMP(), 728 DAY) -> SYSTIMESTAMP - INTERVAL '728' DAY(3)
--   GROUP BY alias                              -> repeat the expression (Oracle cannot group by a SELECT alias)
-- Note: the sample's dates are fixed, so if this returns nothing, widen or remove the date filter.

SELECT TRUNC(oi.created_at, 'IW')                                   AS week_start,
       p.category,
       COUNT(*)                                                      AS items_sold,
       COUNT(CASE WHEN oi.status = 'Returned' THEN 1 END)            AS items_returned,
       ROUND(COUNT(CASE WHEN oi.status = 'Returned' THEN 1 END)
             / NULLIF(COUNT(*), 0), 4)                               AS return_rate,
       ROUND(SUM(oi.sale_price), 2)                                  AS gross_revenue,
       ROUND(SUM(CASE WHEN oi.status = 'Returned' THEN oi.sale_price ELSE 0 END), 2) AS returned_revenue,
       ROUND(SUM(CASE WHEN oi.status = 'Complete' THEN oi.sale_price - p.cost ELSE 0 END), 2) AS gross_margin_kept
FROM order_items oi
JOIN products p ON oi.product_id = p.id
WHERE oi.status IN ('Complete', 'Returned')
  AND oi.created_at >= SYSTIMESTAMP - INTERVAL '728' DAY(3)
GROUP BY TRUNC(oi.created_at, 'IW'), p.category
ORDER BY week_start, p.category;
