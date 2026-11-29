-- 02 (Oracle): where are returns concentrated?
-- Same logic as sql/02_return_rate_overview.sql (BigQuery), rewritten in Oracle SQL.
-- BigQuery -> Oracle changes worth knowing (and explaining in an interview):
--   COUNTIF(x)          -> COUNT(CASE WHEN x THEN 1 END)
--   SAFE_DIVIDE(a, b)   -> a / NULLIF(b, 0)
--   IF(x, a, b)         -> CASE WHEN x THEN a ELSE b END
--   HAVING items >= 500 -> HAVING COUNT(*) >= ...   (Oracle cannot use a SELECT alias in HAVING)
--   backtick table names -> plain table names

WITH delivered_items AS (
  SELECT oi.id,
         oi.status,
         oi.sale_price,
         p.category,
         p.department,
         dc.name AS distribution_center
  FROM order_items oi
  JOIN products p              ON oi.product_id = p.id
  JOIN distribution_centers dc ON p.distribution_center_id = dc.id
  WHERE oi.status IN ('Complete', 'Returned')
)
SELECT category,
       COUNT(*)                                                    AS items,
       COUNT(CASE WHEN status = 'Returned' THEN 1 END)             AS returned_items,
       ROUND(COUNT(CASE WHEN status = 'Returned' THEN 1 END)
             / NULLIF(COUNT(*), 0), 4)                             AS return_rate,
       ROUND(SUM(CASE WHEN status = 'Returned' THEN sale_price ELSE 0 END), 2) AS returned_revenue,
       RANK() OVER (ORDER BY SUM(CASE WHEN status = 'Returned' THEN sale_price ELSE 0 END) DESC)
                                                                   AS revenue_loss_rank
FROM delivered_items
GROUP BY category
HAVING COUNT(*) >= 25          -- the sample is ~5% of the data, so the 500 threshold scales down
ORDER BY returned_revenue DESC
FETCH FIRST 10 ROWS ONLY;      -- Oracle 12c+ row limiting (BigQuery uses LIMIT)
