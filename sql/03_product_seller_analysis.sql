/*
1. Product Category Revenue

Calculates total product revenue for each category
*/
SELECT   c.product_category_name_english,
         SUM(oi.price) AS total_revenue
FROM     Order_Items AS oi
         INNER JOIN
         Products AS p
         ON oi.product_id = p.product_id
         INNER JOIN
         Categories AS c
         ON p.product_category_name = c.product_category_name
GROUP BY c.product_category_name_english
ORDER BY SUM(oi.price) DESC;

/*
2. Category Revenue Share and Ranking

Calculates each category's contribution to total revenue and ranks categories by revenue
*/
WITH     revenue_per_category
AS       (SELECT   c.product_category_name_english,
                   SUM(oi.price) AS total_revenue
          FROM     Order_Items AS oi
                   INNER JOIN
                   Products AS p
                   ON oi.product_id = p.product_id
                   INNER JOIN
                   Categories AS c
                   ON p.product_category_name = c.product_category_name
          GROUP BY c.product_category_name_english)
SELECT   product_category_name_english,
         total_revenue,
         CAST (total_revenue / NULLIF (SUM(total_revenue) OVER (), 0) * 100.0 AS DECIMAL (10, 2)) AS revenue_share_pct,
         DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM     revenue_per_category
ORDER BY total_revenue DESC;

/*
3. YoY Revenue by Category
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
          GROUP BY YEAR(o.order_purchase_timestamp), c.product_category_name_english),
         lag_revenue
AS       (SELECT *,
                 LAG(revenue_per_category_per_year) OVER (PARTITION BY product_category_name_english ORDER BY order_year) AS previous_year_revenue
          FROM   sum_per_year)
SELECT   order_year,
         product_category_name_english,
         revenue_per_category_per_year,
         previous_year_revenue,
         CAST ((revenue_per_category_per_year - previous_year_revenue) / NULLIF (previous_year_revenue, 0) * 100.0 AS DECIMAL (10, 2)) AS revenue_yoy_pct
FROM     lag_revenue
ORDER BY product_category_name_english, order_year;

/*
4. Seller Revenue Share and Cumulative Contribution

Calculates each seller's share of total revenue and cumulative contribution to overall revenue
*/
WITH     grouped_totals
AS       (SELECT   seller_id,
                   SUM(price) AS total_revenue
          FROM     Order_Items
          GROUP BY seller_id),
         seller_share_pct
AS       (SELECT seller_id,
                 total_revenue,
                 total_revenue / NULLIF (SUM(total_revenue) OVER (), 0) * 100.0 AS revenue_share_pct
          FROM   grouped_totals)
SELECT   seller_id,
         total_revenue,
         revenue_share_pct,
         CAST (SUM(revenue_share_pct) OVER (ORDER BY total_revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS DECIMAL (10, 2)) AS cumulative_share_pct
FROM     seller_share_pct
ORDER BY total_revenue DESC;