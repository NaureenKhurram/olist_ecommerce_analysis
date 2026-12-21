-- QUESTION 4: How efficiently are orders delivered


-- 1.1 How long does Olist take to deliver orders, and how does actual delivery performance compare with its estimated delivery dates?
SELECT
	ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
	-- average estimated delivery date
	ROUND(AVG(order_estimated_delivery_date::date - order_purchase_timestamp::date),2) as avg_estimated_delivery_days,
	-- late delivery rate
	ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_late = true) / COUNT(*) , 2) as late_delivery_rates,
	ROUND(AVG(delay_days) FILTER (WHERE delivered_late = true), 2) as avg_delay_days
FROM
	olist.order_delivery 
WHERE
	order_purchase_timestamp >= '2017-01-01'
AND
	order_purchase_timestamp < '2018-09-01';



-- 1.2 monthly delivery preformance

-- Did delivery performance improve or deteriorate over time, and were there particular months with unusually high late-delivery rates?
SELECT
		DATE_TRUNC('month', order_purchase_timestamp)::date as order_month,
		-- total orders
		count(*) as total_orders,
		ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
		ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_late = true) / COUNT(*) , 2) as late_delivery_rate

FROM
	olist.order_delivery 
WHERE
	order_purchase_timestamp >= '2017-01-01'
AND
	order_purchase_timestamp < '2018-09-01'
GROUP BY
	DATE_TRUNC('month', order_purchase_timestamp)::date
ORDER BY
	DATE_TRUNC('month', order_purchase_timestamp)::date



-- 1.3 Does higher order volume correspond with more late deliveries?

SELECT
		DATE_TRUNC('month', order_purchase_timestamp)::date as order_month,
		-- total orders
		count(*) as total_orders,
		ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_late = true) / COUNT(*) , 2) as late_delivery_rate

FROM
	olist.order_delivery 
WHERE
	order_purchase_timestamp >= '2017-01-01'
AND
	order_purchase_timestamp < '2018-09-01'
GROUP BY
	DATE_TRUNC('month', order_purchase_timestamp)::date
ORDER BY
	late_delivery_rate DESC;

-- There is some indication that higher order volumes coincided with higher late-delivery rates, but the relationship isn't consistent.

-- 1.4 WHERE does delivery time get spent

-- Which stage takes longer on average, and where might there be an opportunity to improve delivery efficiency?

SELECT
	ROUND(AVG(approval_to_carrier_days), 2) AS avg_approval_to_carrier_days,
	ROUND(AVG(carrier_to_customer_days), 2) AS avg_carrier_to_customer_days
FROM
	olist.order_delivery 
WHERE
	order_purchase_timestamp >= '2017-01-01'
AND
	order_purchase_timestamp < '2018-09-01';

--Initial finding: The carrier-to-customer stage accounts for the larger share of the delivery timeline and is therefore the more significant area to investigate for potential delivery improvements.


-- whether the time spent at each delivery stage changes from month to month 
SELECT
		DATE_TRUNC('month', order_purchase_timestamp)::date as order_month,
		ROUND(AVG(approval_to_carrier_days), 2) AS avg_approval_to_carrier_days,
		ROUND(AVG(carrier_to_customer_days), 2) AS avg_carrier_to_customer_days,
		ROUND(100.0 * COUNT(*) FILTER (WHERE delivered_late = true) / COUNT(*) , 2) as late_delivery_rate
FROM
	olist.order_delivery 
WHERE
	order_purchase_timestamp >= '2017-01-01'
AND
	order_purchase_timestamp < '2018-09-01'
GROUP BY
	DATE_TRUNC('month', order_purchase_timestamp)::date
ORDER BY
	DATE_TRUNC('month', order_purchase_timestamp)::date;


/*
	The carrier-to-customer stage accounts for most of the delivery timeline and shows greater monthly variation than the approval-to-carrier stage. 
	Longer carrier-to-customer times generally coincided with higher late-delivery rates, particularly in November 2017 and February–March 2018. 
	This suggests that the transportation and final delivery stage may be an important area for operational improvement, 
	although the analysis does not establish causation.

*/
