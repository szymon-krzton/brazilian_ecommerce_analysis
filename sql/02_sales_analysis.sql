/*
Sections:
1. Monthly Orders
2. Monthly Revenue
3. Monthly Average Order Value (AOV)
4. Month-over-Month (MoM) Analysis
5. Year-over-Year (YoY) Analysis
*/

/*
1. Monthly Orders

Number of orders placed in each month
*/

SELECT   YEAR(order_purchase_timestamp) AS order_year,
         MONTH(order_purchase_timestamp) AS order_month,
         COUNT(*) AS orders_count
FROM     Orders
GROUP BY YEAR(order_purchase_timestamp), MONTH(order_purchase_timestamp)
ORDER BY YEAR(order_purchase_timestamp), MONTH(order_purchase_timestamp);


/*
2. Monthly Revenue

Total product revenue generated in each month
*/

SELECT   YEAR(o.order_purchase_timestamp) AS order_year,
         MONTH(o.order_purchase_timestamp) AS order_month,
         SUM(oi.price) AS total_revenue
FROM     Orders AS o
         INNER JOIN
         Order_Items AS oi
         ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp)
ORDER BY YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp);


/*
3. Monthly Average Order Value (AOV)

Average order value generated in each month
*/

SELECT   YEAR(o.order_purchase_timestamp) AS order_year,
         MONTH(o.order_purchase_timestamp) AS order_month,
         SUM(oi.price) * 1.0 / COUNT(DISTINCT o.order_id) AS aov
FROM     Orders AS o
         INNER JOIN
         Order_Items AS oi
         ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp)
ORDER BY YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp);


/*
4. Month-over-month Revenue Growth

Calculates monthly revenue changes compared to the previous month
*/

WITH   revenue_per_month
AS     (SELECT   YEAR(o.order_purchase_timestamp) AS order_year,
                 MONTH(o.order_purchase_timestamp) AS order_month,
                 SUM(oi.price) AS total_revenue
        FROM     Orders AS o
                 INNER JOIN
                 Order_Items AS oi
                 ON o.order_id = oi.order_id
        GROUP BY YEAR(o.order_purchase_timestamp), MONTH(o.order_purchase_timestamp)),
       prev_month
AS     (SELECT *,
               LAG(total_revenue) OVER (ORDER BY order_year, order_month) AS prev_month_revenue
        FROM   revenue_per_month)
SELECT *,
       CAST ((total_revenue - prev_month_revenue) / NULLIF (prev_month_revenue, 0) * 100.0 AS DECIMAL (10, 2)) AS month_to_month_change_pct
FROM   prev_month;


/*
5. Year-over-Year (YoY) Analysis
*/

/*
Top 5 YoY Revenue Increases (January-August)

Identifies the five product categories with the largest absolute revenue increases in January-August 2018 compared to the same period in 2017
*/

WITH     sum_per_year
AS       (SELECT   YEAR(o.order_purchase_timestamp) AS order_year,
                   c.product_category_name_english,
                   SUM(oi.price) AS revenue_per_category_per_year
          FROM     Orders AS o
                   INNER JOIN
                   Order_Items AS oi
                   ON o.order_id = oi.order_id
                   INNER JOIN
                   Products AS p
                   ON oi.product_id = p.product_id
                   INNER JOIN
                   Categories AS c
                   ON p.product_category_name = c.product_category_name
          WHERE    MONTH(o.order_purchase_timestamp) BETWEEN 1 AND 8
          GROUP BY YEAR(o.order_purchase_timestamp), c.product_category_name_english),
         lag_revenue
AS       (SELECT *,
                 LAG(revenue_per_category_per_year) OVER (PARTITION BY product_category_name_english ORDER BY order_year) AS previous_year_revenue
          FROM   sum_per_year),
         revenue_yoy
AS       (SELECT *,
                 revenue_per_category_per_year - previous_year_revenue AS revenue_change_yoy
          FROM   lag_revenue)
SELECT   TOP (5) product_category_name_english,
                 revenue_change_yoy
FROM     revenue_yoy
WHERE    order_year = 2018
         AND revenue_change_yoy > 0
ORDER BY revenue_change_yoy DESC;

/*
Top 5 YoY Revenue Growth (%)

Identifies the five product categories with the highest percentage revenue growth compared to the same period in previous year
*/

WITH     sum_per_year
AS       (SELECT   YEAR(o.order_purchase_timestamp) AS order_year,
                   c.product_category_name_english,
                   SUM(oi.price) AS revenue_per_category_per_year
          FROM     Orders AS o
                   INNER JOIN
                   Order_Items AS oi
                   ON o.order_id = oi.order_id
                   INNER JOIN
                   Products AS p
                   ON oi.product_id = p.product_id
                   INNER JOIN
                   Categories AS c
                   ON p.product_category_name = c.product_category_name
          WHERE    MONTH(o.order_purchase_timestamp) BETWEEN 1 AND 8
          GROUP BY YEAR(o.order_purchase_timestamp), c.product_category_name_english),
         lag_revenue
AS       (SELECT *,
                 LAG(revenue_per_category_per_year) OVER (PARTITION BY product_category_name_english ORDER BY order_year) AS previous_year_revenue
          FROM   sum_per_year),
         revenue_yoy
AS       (SELECT *,
                 CAST ((revenue_per_category_per_year - previous_year_revenue) / NULLIF (previous_year_revenue, 0) * 100.0 AS DECIMAL (10, 2)) AS revenue_change_yoy_pct
          FROM   lag_revenue)
SELECT   TOP (5) product_category_name_english,
                 revenue_change_yoy_pct
FROM     revenue_yoy
WHERE    order_year = 2018
         AND revenue_change_yoy_pct > 0
ORDER BY revenue_change_yoy_pct DESC;