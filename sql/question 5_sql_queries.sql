-- Q5: Are delivery delays associated with customer satisfaction?

-- business question: Are delivery delays associated with customer satisfaction?

SELECT
		ROUND(AVG(review_score) FILTER (WHERE delivered_late = false), 2) as avg_review_on_time,
		ROUND(AVG(review_score) FILTER (WHERE delivered_late = true), 2) as avg_review_late
FROM
	olist.order_delivery od
INNER JOIN 
	olist.order_review orr
ON od.order_id = orr.order_id
WHERE
	od.order_purchase_timestamp >= '2017-01-01'
AND
	od.order_purchase_timestamp < '2018-09-01'
AND od.delivered_late IS NOT NULL
AND orr.review_score IS NOT NULL;

-- review score distribution (the distribution of review scores (1–5 stars) for late versus on-time/early deliveries)


SELECT
		od.delivered_late, 
		orr.review_score,
		count(review_score) as num_of_reviews,
		ROUND ( 100.0 * count(review_score) / sum(count(review_score)) over(partition by od.delivered_late), 2) as review_pct
FROM
	olist.order_delivery od
INNER JOIN 
	olist.order_review orr
ON od.order_id = orr.order_id
WHERE
		od.order_purchase_timestamp >= '2017-01-01'
	AND
		od.order_purchase_timestamp < '2018-09-01'
	AND 
		od.delivered_late IS NOT NULL
	AND 
		orr.review_score IS NOT NULL
GROUP BY 
		od.delivered_late, orr.review_score
ORDER BY
	review_pct DESC;

/*
	Late deliveries are strongly associated with lower customer review scores. 
	More than half of reviews for late deliveries were 1-star ratings, compared with 6.6% for on-time or early deliveries. 
	Conversely, 62.27% of on-time or early deliveries received 5 stars, compared with only 16.56% of late deliveries. 
	This suggests that delivery performance is an important factor associated with customer satisfaction. 
	However, the analysis establishes an association, not causation.


*/