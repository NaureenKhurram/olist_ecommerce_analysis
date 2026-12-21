-- QUESTION 6: SELLER CONTRIBUTION TO GMV AND OPERATIONAL PERFORMANCE

-- How do sellers contribute to sales and operational performance?

SELECT
	s.seller_id, 
	s.seller_state as seller_state,
	COUNT(DISTINCT oa.order_id) as total_orders_handled,
	COUNT(oi.order_item_id) as total_items,
	SUM(oi.price) as total_gmv
FROM
	olist.order_analysis oa
INNER JOIN olist.order_items oi
	on oa.order_id = oi.order_id
INNER JOIN olist.sellers s
	on oi.seller_id = s.seller_id
WHERE
		oa.eligible_for_sales_overview = TRUE
	AND
		oa.order_purchase_timestamp >= '2017-01-01'
	AND
		oa.order_purchase_timestamp < '2018-09-01'
GROUP BY 
	s.seller_id, s.seller_state

-- sellerss delivery performance


SELECT
	s.seller_id, 
	COUNT(DISTINCT oa.order_id) as total_orders_handled,
	count(oa.delivered_late) FILTER (WHERE oa.delivered_late = true) as late_deliveries,
	ROUND(avg(oa.delivery_days),2) as avg_delivery_days
FROM
	olist.order_analysis oa
INNER JOIN olist.order_items oi
	on oa.order_id = oi.order_id
INNER JOIN olist.sellers s
	on oi.seller_id = s.seller_id
WHERE
		oa.eligible_for_delivery_analysis = TRUE
	AND
		oa.order_purchase_timestamp >= '2017-01-01'
	AND
		oa.order_purchase_timestamp < '2018-09-01'
GROUP BY 
	s.seller_id
order by
	total_orders_handled DESC, s.seller_id


-- checking

SELECT distinct
	s.seller_id,
	oa.order_id as order_id,
	oa.delivered_late as late_delivered,
	oa.delivery_days as delivery_days
FROM
	olist.order_analysis oa
INNER JOIN olist.order_items oi
	on oa.order_id = oi.order_id
INNER JOIN olist.sellers s
	on oi.seller_id = s.seller_id
WHERE
	oa.eligible_for_delivery_analysis = TRUE
	AND
		oa.order_purchase_timestamp >= '2017-01-01'
	AND
		oa.order_purchase_timestamp < '2018-09-01'
order by
		s.seller_id, oa.order_id


---- TEST RUN

WITH seller_orders AS (
    SELECT distinct
	s.seller_id,
	oa.order_id as order_id,
	oa.delivered_late as late_delivered,
	oa.delivery_days as delivery_days
	FROM
		olist.order_analysis oa
	INNER JOIN olist.order_items oi
		on oa.order_id = oi.order_id
	INNER JOIN olist.sellers s
		on oi.seller_id = s.seller_id
	WHERE
		oa.eligible_for_delivery_analysis = TRUE
		AND
			oa.order_purchase_timestamp >= '2017-01-01'
		AND
			oa.order_purchase_timestamp < '2018-09-01'
)
SELECT
	seller_id,
	count(order_id) as total_orders_handled,
	count(*) FILTER (WHERE late_delivered = true) as late_delivery_count,
	ROUND(100.0 * COUNT(*) FILTER (WHERE late_delivered = true) / COUNT(*) , 2) as late_delivery_rate,
	ROUND(avg(delivery_days), 2) as avg_delivery_time
FROM seller_orders
GROUP BY
	seller_id
HAVING 
		count(order_id) > 30
order by 
	total_orders_handled DESC, late_delivery_rate DESC;


/*

Important limitation
We should be careful about attributing delays directly to sellers. 
An order can contain products from multiple sellers, and all associated sellers receive the same delivery outcome in our analysis. 
Delivery performance can also depend on geography, distance and logistics.

*/
/*
SELECT
    s.seller_id,
    oa.order_id,
    COUNT(*) AS row_count
FROM olist.order_analysis oa
INNER JOIN olist.order_items oi
    ON oa.order_id = oi.order_id
INNER JOIN olist.sellers s
    ON oi.seller_id = s.seller_id
WHERE oa.eligible_for_delivery_analysis = TRUE
  AND oa.order_purchase_timestamp >= '2017-01-01'
  AND oa.order_purchase_timestamp < '2018-09-01'
GROUP BY s.seller_id, oa.order_id
HAVING COUNT(*) > 1
ORDER BY row_count DESC
LIMIT 10;
*/

--