-- Retail revenue from customers who were reached by each media channel.
SELECT
  e.channel,
  COUNT(DISTINCT p.customer_hash) AS reached_purchasers,
  SUM(p.order_value) AS revenue
FROM media_exposures e
INNER JOIN retail_purchases p
  ON e.customer_hash = p.customer_hash
GROUP BY e.channel
