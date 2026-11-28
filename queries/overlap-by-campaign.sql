-- How many retail customers each campaign reached.
SELECT
  e.campaign_id,
  COUNT(DISTINCT p.customer_hash) AS overlapping_customers
FROM media_exposures e
INNER JOIN retail_purchases p
  ON e.customer_hash = p.customer_hash
GROUP BY e.campaign_id
