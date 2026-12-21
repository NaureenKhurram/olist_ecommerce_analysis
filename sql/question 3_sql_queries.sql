-- business question 3: where are customers located and how are sales distributed geographically


-- 1.1 sales and order distribution by customer state


SELECT
	customer_state,
	count(distinct order_id) as total_orders,
	ROUND (SUM(gmv), 2) as total_gmv,
	ROUND(

		100.0 * sum(gmv) / sum(sum(gmv)) over (),
		2
	) as gmv_share_pct
FROM
	olist.order_analysis
WHERE
		eligible_for_sales_overview = TRUE
	AND
		order_purchase_timestamp >= '2017-01-01'
	AND
		order_purchase_timestamp < '2018-09-01'
GROUP BY customer_state
order by total_gmv DESC;


-- 1.2 unique customers by state

SELECT
	customer_state,
	COUNT(DISTINCT customer_unique_id) as unique_customers,
	COUNT(DISTINCT order_id) AS total_orders
FROM
	olist.order_analysis
WHERE
		eligible_for_sales_overview = TRUE
	AND
		order_purchase_timestamp >= '2017-01-01'
	AND
		order_purchase_timestamp < '2018-09-01'
GROUP BY customer_state
order by unique_customers DESC;

-- 1.3 repeat customers summary


WITH Customer_orders AS(

	SELECT
	customer_unique_id as unique_customer,
	COUNT(DISTINCT order_id) as total_orders

	FROM
	olist.order_analysis
	WHERE
		eligible_for_sales_overview = TRUE
	AND
		order_purchase_timestamp >= '2017-01-01'
	AND
		order_purchase_timestamp < '2018-09-01'
	GROUP BY customer_unique_id
)

SELECT 
	
	count(unique_customer) as total_customers,

	COUNT(*) FILTER (where total_orders > 1) as repeat_customers,

	ROUND(100.0 * COUNT(*) FILTER (where total_orders > 1) / COUNT(*), 2) AS repeat_customer_pct
FROM
	Customer_orders;



-- 1.4 location of sellers

SELECT
	s.seller_state as seller_state,
	COUNT(distinct s.seller_id) as unique_sellers,
	COUNT(DISTINCT oa.order_id) as total_orders,
	SUM(oi.price) as total_gmv,
	ROUND(100.0 * sum(oi.price) / sum(sum(oi.price)) over()  , 2) AS gmv_share_pct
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
	s.seller_state
ORDER BY
	gmv_share_pct DESC;