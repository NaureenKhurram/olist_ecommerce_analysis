-- business question 1: how has Olist's sales performance changed over time

-- monthly sales baseline

-- GMV, number of orders, average order value (AOV), average items per order

-- using delivered orders only

-- 1.1 monthly sales summary

	/* reporting period: Jan 2017 to Aug 2018  */

SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::date AS sales_month,

    COUNT(*) AS delivered_orders,

    ROUND(SUM(gmv), 2) AS monthly_gmv,

    ROUND(
        SUM(gmv) / COUNT(*)::numeric,
        2
    ) AS average_order_value,

    ROUND(
        AVG(item_count)::numeric,
        2
    ) AS average_items_per_order

FROM olist.order_analysis

WHERE eligible_for_delivery_analysis = TRUE
  AND order_purchase_timestamp >= DATE '2017-01-01'
  AND order_purchase_timestamp < DATE '2018-09-01'

GROUP BY 1
ORDER BY 1;


-- 1.2 monthly growth

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_purchase_timestamp)::date AS sales_month,
        COUNT(*) AS delivered_orders,
        SUM(gmv) AS monthly_gmv
    FROM olist.order_analysis
    WHERE eligible_for_delivery_analysis = TRUE
      AND order_purchase_timestamp >= DATE '2017-01-01'
      AND order_purchase_timestamp < DATE '2018-09-01'
    GROUP BY 1
),
growth AS (
    SELECT
        *,
        LAG(monthly_gmv) OVER (
            ORDER BY sales_month
        ) AS previous_month_gmv,

        LAG(monthly_gmv, 12) OVER (
            ORDER BY sales_month
        ) AS previous_year_gmv,

        LAG(delivered_orders) OVER (
            ORDER BY sales_month
        ) AS previous_month_orders,

        LAG(delivered_orders, 12) OVER (
            ORDER BY sales_month
        ) AS previous_year_orders

    FROM monthly_sales
)
SELECT
    sales_month,
    delivered_orders,
    ROUND(monthly_gmv, 2) AS monthly_gmv,

    ROUND(
        100.0 * (monthly_gmv - previous_month_gmv)
        / NULLIF(previous_month_gmv, 0), 2
    ) AS mom_gmv_growth_pct,

    ROUND(
        100.0 * (monthly_gmv - previous_year_gmv)
        / NULLIF(previous_year_gmv, 0), 2
    ) AS yoy_gmv_growth_pct,

    ROUND(
        100.0 * (delivered_orders - previous_month_orders)
        / NULLIF(previous_month_orders, 0), 2
    ) AS mom_orders_growth_pct,

    ROUND(
        100.0 * (delivered_orders - previous_year_orders)
        / NULLIF(previous_year_orders, 0), 2
    ) AS yoy_orders_growth_pct

FROM growth
ORDER BY sales_month;


-- 1.3 cancellation rates


SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::date AS order_month,

    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE order_status = 'canceled'
    ) AS canceled_orders,

    COUNT(*) FILTER (
        WHERE order_status = 'unavailable'
    ) AS unavailable_orders,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE order_status = 'canceled'
        ) / COUNT(*), 2
            WHERE order_status IN ('canceled', 'unavailable')
    ) AS cancellation_rate_pct,

    ROUND(
        100.0 * COUNT(*) FILTER (
        ) / COUNT(*), 2
    ) AS canceled_unavailable_rate_pct

FROM olist.orders

WHERE order_purchase_timestamp >= DATE '2017-01-01'
  AND order_purchase_timestamp < DATE '2018-09-01'

GROUP BY 1
ORDER BY 1;


-- 1.4 	order status breakdown

SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_orders
FROM olist.orders
WHERE order_purchase_timestamp >= DATE '2017-01-01'
  AND order_purchase_timestamp < DATE '2018-09-01'
GROUP BY order_status
ORDER BY order_count DESC;