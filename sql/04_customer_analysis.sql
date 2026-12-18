/*
Sections:
1. Customer Revenue & AOV
2. Customer Retention
3. Customer Value Analysis & Segmentation
4. RFM Segmentation
*/
/*
1. Customer Revenue & AOV

Calculates customer-level metrics:
- Total revenue
- Number of orders
- Average order value (AOV)

Customers are identified by customer_unique_id
*/
SELECT   c.customer_unique_id,
         SUM(oi.price) AS total_revenue,
         COUNT(DISTINCT o.order_id) AS orders_count,
         CAST (SUM(oi.price) / NULLIF (COUNT(DISTINCT o.order_id), 0) AS DECIMAL (10, 2)) AS aov,
         MIN(o.order_purchase_timestamp) AS first_order_date,
         MAX(o.order_purchase_timestamp) AS last_order_date
FROM     Customers AS c
         INNER JOIN
         Orders AS o
         ON c.customer_id = o.customer_id
         INNER JOIN
         Order_Items AS oi
         ON o.order_id = oi.order_id
GROUP BY c.customer_unique_id;

/*
2. Customer Retention

Analyzes customer retention and repeat purchase behavior.

Metrics:
- Total number of customers.
- Number of returning customers (more than one order).
- Percentage of returning customers.
- Monthly active customers.
- Monthly returning customers.
- Monthly share of returning customers among all active customers.

Customers are identified by customer_unique_id.
*/
WITH   orders_cnt
AS     (SELECT   c.customer_unique_id,
                 COUNT(DISTINCT o.order_id) AS orders_count
        FROM     Orders AS o
                 INNER JOIN
                 Customers AS c
                 ON o.customer_id = c.customer_id
        GROUP BY c.customer_unique_id)
SELECT COUNT(customer_unique_id) AS customers_count,
       COUNT(CASE WHEN orders_count > 1 THEN customer_unique_id END) AS returning_customers,
       COUNT(CASE WHEN orders_count > 1 THEN customer_unique_id END) / NULLIF (COUNT(customer_unique_id) * 1.0, 0) * 100.0 AS returning_customers_pct
FROM   orders_cnt;

WITH     first_orders
AS       (SELECT   c.customer_unique_id,
                   MIN(order_purchase_timestamp) AS first_order
          FROM     Orders AS o
                   INNER JOIN
                   Customers AS c
                   ON o.customer_id = c.customer_id
          GROUP BY c.customer_unique_id),
         monthly_orders
AS       (SELECT c.customer_unique_id,
                 YEAR(o.order_purchase_timestamp) AS order_year,
                 MONTH(o.order_purchase_timestamp) AS order_month
          FROM   Orders AS o
                 INNER JOIN
                 Customers AS c
                 ON o.customer_id = c.customer_id),
         compare_months
AS       (SELECT mo.customer_unique_id,
                 mo.order_year,
                 mo.order_month,
                 YEAR(fo.first_order) AS first_order_year,
                 MONTH(fo.first_order) AS first_order_month
          FROM   monthly_orders AS mo
                 INNER JOIN
                 first_orders AS fo
                 ON mo.customer_unique_id = fo.customer_unique_id),
         customer_types
AS       (SELECT *,
                 CASE WHEN order_year > first_order_year
                           OR (order_year = first_order_year
                               AND order_month > first_order_month) THEN 'Returning' ELSE 'First' END AS customer_type
          FROM   compare_months)
SELECT   order_year,
         order_month,
         COUNT(DISTINCT customer_unique_id) AS customers_count,
         COUNT(DISTINCT CASE WHEN customer_type = 'Returning' THEN customer_unique_id END) AS returning_customers,
         COUNT(DISTINCT CASE WHEN customer_type = 'Returning' THEN customer_unique_id END) * 1.0 / COUNT(DISTINCT customer_unique_id) * 100 AS returning_customers_pct
FROM     customer_types
GROUP BY order_year, order_month
ORDER BY order_year, order_month;

/*
3. Customer Value Analysis & Segmentation

Analyzes historical customer value and groups customers based on
their generated revenue.

Metrics:
- Total revenue per customer.
- Number of orders per customer.
- Average order value (AOV).
- First and last order date.
- Customer lifetime in days.
- Customer revenue ranking.
- Customer segmentation into High, Medium and Low Value groups.

Customers are identified by customer_unique_id.
Revenue is calculated using product prices (Order_Items.price),
excluding freight costs.
*/
WITH     customer_segments
AS       (SELECT   c.customer_unique_id,
                   SUM(oi.price) AS customer_revenue,
                   COUNT(DISTINCT o.order_id) AS customer_orders_count,
                   CAST (SUM(oi.price) / NULLIF (COUNT(DISTINCT o.order_id), 0) AS DECIMAL (10, 2)) AS customer_aov,
                   MIN(o.order_purchase_timestamp) AS first_order_date,
                   MAX(o.order_purchase_timestamp) AS last_order_date,
                   DATEDIFF(DAY, MIN(o.order_purchase_timestamp), MAX(o.order_purchase_timestamp)) AS customer_lifetime_days,
                   DENSE_RANK() OVER (ORDER BY SUM(oi.price) DESC) AS customer_revenue_rank,
                   CASE WHEN NTILE(10) OVER (ORDER BY SUM(oi.price)) = 10 THEN 'High Value' WHEN NTILE(10) OVER (ORDER BY SUM(oi.price)) <= 5 THEN 'Low Value' ELSE 'Medium Value' END AS customer_segment
          FROM     Customers AS c
                   INNER JOIN
                   Orders AS o
                   ON c.customer_id = o.customer_id
                   INNER JOIN
                   Order_Items AS oi
                   ON o.order_id = oi.order_id
          GROUP BY c.customer_unique_id)
SELECT   customer_segment,
         SUM(customer_revenue) AS total_revenue,
         COUNT(*) AS customers_count,
         AVG(customer_revenue) AS average_customer_revenue,
         AVG(customer_orders_count * 1.0) AS average_orders_count,
         AVG(customer_aov) AS average_customer_aov,
         SUM(customer_revenue) / SUM(SUM(customer_revenue)) OVER () * 100 AS revenue_share_pct
FROM     customer_segments
GROUP BY customer_segment;

/*
4. RFM Customer Segmentation

Segments customers based on three behavioral metrics:

- Recency - how recently a customer made a purchase
- Frequency - how many orders a customer placed
- Monetary - how much revenue a customer generated

Customers are assigned RFM scores and classified into behavioral segments.
*/
WITH     rfm_base
AS       (SELECT   c.customer_unique_id,
                   MAX(o.order_purchase_timestamp) AS last_order_date,
                   DATEDIFF(DAY, MAX(o.order_purchase_timestamp), '2018-10-18') AS recency_days,
                   COUNT(DISTINCT o.order_id) AS frequency,
                   SUM(oi.price) AS monetary
          FROM     Customers AS c
                   INNER JOIN
                   Orders AS o
                   ON c.customer_id = o.customer_id
                   INNER JOIN
                   Order_Items AS oi
                   ON o.order_id = oi.order_id
          GROUP BY c.customer_unique_id),
         rfm_scored
AS       (SELECT *,
                 CASE WHEN recency_days <= 143 THEN 5 WHEN recency_days > 143
                                                           AND recency_days <= 227 THEN 4 WHEN recency_days > 227
                                                                                               AND recency_days <= 318 THEN 3 WHEN recency_days > 318
                                                                                                                                   AND recency_days <= 434 THEN 2 ELSE 1 END AS recency_score,
                 CASE WHEN frequency = 1 THEN 1 WHEN frequency = 2 THEN 2 WHEN frequency = 3 THEN 3 WHEN frequency > 5 THEN 5 ELSE 4 END AS frequency_score,
                 CASE WHEN monetary <= 39.9 THEN 1 WHEN monetary > 39.9
                                                        AND monetary <= 69.9 THEN 2 WHEN monetary > 69.9
                                                                                         AND monetary <= 109.9 THEN 3 WHEN monetary > 109.9
                                                                                                                           AND monetary <= 179.9 THEN 4 ELSE 5 END AS monetary_score
          FROM   rfm_base),
         rfm_final
AS       (SELECT *,
                 CONCAT(recency_score, frequency_score, monetary_score) AS rfm_score,
                 recency_score + frequency_score + monetary_score AS rfm_total_score,
                 CASE WHEN recency_score >= 4
                           AND frequency_score >= 2
                           AND monetary_score >= 4 THEN 'Champions' WHEN recency_score >= 3
                                                                         AND frequency_score >= 2 THEN 'Loyal Customers' WHEN recency_score >= 4
                                                                                                                              AND frequency_score = 1
                                                                                                                              AND monetary_score >= 3 THEN 'Potential Loyalists' WHEN recency_score = 5
                                                                                                                                                                                      AND frequency_score = 1
                                                                                                                                                                                      AND monetary_score <= 2 THEN 'Recent Customers' WHEN recency_score >= 3
                                                                                                                                                                                                                                           AND frequency_score = 1
                                                                                                                                                                                                                                           AND monetary_score >= 4 THEN 'Big Spenders' WHEN recency_score <= 2
                                                                                                                                                                                                                                                                                            AND frequency_score >= 2 THEN 'At Risk' WHEN recency_score <= 2
                                                                                                                                                                                                                                                                                                                                         AND frequency_score = 1 THEN 'Hibernating' ELSE 'Others' END AS customer_segment
          FROM   rfm_scored)
SELECT   customer_segment,
         COUNT(*) AS customers_count,
         COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS customers_share_pct,
         SUM(monetary) AS total_revenue,
         AVG(monetary) AS avg_customer_revenue,
         SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER () AS revenue_share_pct,
         AVG(recency_days) AS average_recency_days,
         MIN(recency_days) AS min_recency_days,
         MAX(recency_days) AS max_recency_days,
         AVG(frequency * 1.0) AS avg_frequency
FROM     rfm_final
GROUP BY customer_segment;