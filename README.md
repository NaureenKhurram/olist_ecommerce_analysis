# Olist E-commerce: Sales & Operational Performance Analysis

## Project Overview
An end-to-end analysis of the Olist Brazilian e-commerce public dataset using PostgreSQL and Power BI.

The project examines sales performance, customer geography, delivery efficiency, customer satisfaction and seller performance to identify business trends and operational areas requiring attention.

**Reporting period:** January 2017 – August 2018

**Business Questions**

The analysis addresses six business questions:
1.	How has sales performance changed over time?
2.	Which product categories contribute most to sales?
3.	Where are customers located, and how are sales distributed geographically?
4.	How efficiently are orders delivered?
5.	Are delivery delays associated with customer satisfaction?
6.	How do sellers contribute to sales and operational performance?

**Tools & Technologies**

•	PostgreSQL: Data preparation, validation, SQL analysis, CTEs, aggregations and analytical views.|

•	Power BI: Data modelling, DAX measures and interactive dashboard development.

•	DAX: KPI calculations, sales metrics, delivery performance and seller-level measures.


**Key Findings** 

1. Sales Performance
•	November 2017 recorded the highest monthly GMV and delivered order volume.

•	Sales growth was primarily associated with increased order volume rather than a substantial increase in average order value.

•	The top five product categories accounted for approximately 39.9% of GMV (presented through SQL results, not a dashboard visual)

2. Customer Geography

•	São Paulo accounted for 38.3% of customer orders, followed by Rio de Janeiro (13.4%) and Minas Gerais (11.7%).

•	The three largest customer states represented approximately 63.4% of customers' orders.

3. Delivery Performance

•	Average actual delivery time was 12.54 days, compared with an estimated 24.28 days.

•	Overall, 6.79% of eligible delivered orders arrived late.

•	Delivery delays varied considerably by month, with performance improving after the first quarter of 2018.

4. Customer Satisfaction

•	Orders delivered on time or early received an average review score of 4.29, compared with 2.27 for late deliveries.

•	This indicates a strong association between delivery performance and customer satisfaction, although it does not establish causation.

5. Seller Performance

•	Seller performance was assessed using delivered order volume and late delivery rates.

•	The analysis identified differences in operational performance across higher-volume sellers.

•	Seller comparisons were based on a minimum order-volume threshold in the SQL analysis.

**Power BI Dashboard**

The dashboard presents the findings across three pages:

1.	Sales Performance Overview – GMV, delivered orders, average order value, cancellation rate and monthly trends.

2.	Geography & Delivery Performance – Customer distribution, monthly late delivery rates and actual versus estimated delivery times.

3.	Customer Satisfaction & Seller Performance – Review-score comparisons and seller-level delivery performance.

### Sales Performance Overview

![Sales Performance](power_bi/screenshots/01_sales%20performance%20dashboard.png)

### Geography & Delivery Performance

![Geography and Delivery](power_bi/screenshots/02_geography%20and%20delivery%20performance%20dashboard.png)

### Customer Satisfaction & Seller Performance

![Customer Satisfaction and Seller Performance](power_bi/screenshots/03_customer%20satisfaction%20and%20seller%20performance.png)

**Methodology & Important Definitions**

•	GMV: Calculated using the total value of individual product items sold, excluding freight. GMV should not be interpreted as profit or net revenue.

•	Sales analysis: Uses eligible delivered orders as the completed-sales measure.

•	Delivery analysis: Includes eligible delivered orders with a recorded customer delivery date.

•	Customer satisfaction: Compares average review scores for on-time/early and late deliveries.

•	Seller performance: Uses seller-order-level analysis to avoid counting the same seller/order combination more than once.

**Limitations**

•	The dataset reflects Olist's business activity between 2017 and 2018 and may not reflect its current business performance.

•	The analysis is observational; relationships between delivery delays and review scores should not be interpreted as causal.

•	For orders involving multiple sellers, the order's delivery outcome is attributed to each participating seller. This should be considered when interpreting seller-level results.

•	GMV represents product value and does not account for operating costs, refunds or profitability.

**Project Outcome**

This project demonstrates an end-to-end analytical workflow, from relational data preparation and SQL-based business analysis to DAX calculations and Power BI reporting.

The focus is on translating e-commerce data into clear, defensible business findings and communicating operational performance through visual analysis.
