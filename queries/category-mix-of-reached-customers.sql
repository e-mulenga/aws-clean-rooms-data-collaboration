-- Which product categories customers reached by a campaign buy.
SELECT
  e.campaign_id,
  p.product_category,
  COUNT(DISTINCT p.customer_hash) AS customers,
  SUM(p.order_value) AS revenue
FROM media_exposures e
INNER JOIN retail_purchases p
  ON e.customer_hash = p.customer_hash
GROUP BY e.campaign_id, p.product_category
