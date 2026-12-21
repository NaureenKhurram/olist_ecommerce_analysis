
-- creating a view for orders based on their status
CREATE OR REPLACE VIEW olist.valid_orders AS

SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    CASE
        WHEN order_status NOT IN ('canceled', 'unavailable')
        THEN TRUE
        ELSE FALSE
    END AS eligible_for_sales_overview,

    CASE
        WHEN order_status = 'delivered'
        THEN TRUE
        ELSE FALSE
    END AS eligible_for_delivery_analysis
	
FROM olist.orders;

-- create a view for revenue

CREATE OR REPLACE VIEW olist.order_revenue AS
SELECT
    order_id,
    SUM(price) AS gmv,
    SUM(freight_value) AS total_freight,
    COUNT(*) AS item_count,
    COUNT(DISTINCT seller_id) AS seller_count
FROM olist.order_items
GROUP BY order_id;

-- view for delivery times

CREATE OR REPLACE VIEW olist.order_delivery AS
SELECT
    order_id,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    EXTRACT(EPOCH FROM (
        order_delivered_customer_date - order_purchase_timestamp
    )) / 86400.0 AS delivery_days,

    EXTRACT(EPOCH FROM (
        order_delivered_carrier_date - order_approved_at
    )) / 86400.0 AS approval_to_carrier_days,

    EXTRACT(EPOCH FROM (
        order_delivered_customer_date - order_delivered_carrier_date
    )) / 86400.0 AS carrier_to_customer_days,

    (order_delivered_customer_date::date -
     order_estimated_delivery_date::date) AS delay_days,

    CASE
        WHEN order_delivered_customer_date IS NULL THEN NULL
        WHEN order_delivered_customer_date::date >
             order_estimated_delivery_date::date THEN TRUE
        ELSE FALSE
    END AS delivered_late

FROM olist.orders
WHERE order_status = 'delivered';

-- create 1 review per order 

CREATE OR REPLACE VIEW olist.order_review AS
SELECT
    order_id,
    review_id,
    review_score,
    review_creation_date,
    review_answer_timestamp
FROM (
    SELECT
        order_id,
        review_id,
        review_score,
        review_creation_date,
        review_answer_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY review_creation_date DESC NULLS LAST,
                     review_answer_timestamp DESC NULLS LAST,
                     review_id DESC
        ) AS rn
    FROM olist.order_reviews
) ranked
WHERE rn = 1;

-- creating 1 order_analysis view by joining all views

CREATE OR REPLACE VIEW olist.order_analysis AS
SELECT
    vo.order_id,
    vo.customer_id,
    c.customer_unique_id,
    c.customer_state,
    vo.order_status,
    vo.order_purchase_timestamp,
    vo.eligible_for_sales_overview,
    vo.eligible_for_delivery_analysis,

    r.gmv,
    r.total_freight,
    r.item_count,
    r.seller_count,

    d.delivery_days,
    d.approval_to_carrier_days,
    d.carrier_to_customer_days,
    d.delay_days,
    d.delivered_late,

    rev.review_score

FROM olist.valid_orders vo
LEFT JOIN olist.customers c
    ON vo.customer_id = c.customer_id
LEFT JOIN olist.order_revenue r
    ON vo.order_id = r.order_id
LEFT JOIN olist.order_delivery d
    ON vo.order_id = d.order_id
LEFT JOIN olist.order_review rev
    ON vo.order_id = rev.order_id;


-- validating one row per order
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_rows
FROM olist.order_analysis;