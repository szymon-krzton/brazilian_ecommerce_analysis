Brazilian E-Commerce Data Analysis

Project Overview

The goal of the project is to analyze sales performance, customer behaviour, seller performance, customer retention and customer segmentation in the Brazilian market using a public dataset from the Brazilian e-commerce platform Olist.

Tools & Technologies
Python - data exploration and analysis
Pandas - data manipulation and cleaning
NumPy - numerical operations
Matplotlib - data visualization
SQL Server - data querying and business analysis
Power BI - interactive dashboard

Dataset

The dataset contains information about:
- Customers
- Orders
- Products
- Sellers
- Payments
- Reviews

The data covers the period from September 2016 to October 2018.

Project Structure

brazilian_ecomm_analysis/
│
├── data/
│   ├── raw/
│   └── processed/
│
├── notebooks/
│   └── 01_data_exploration.ipynb
│
├── sql/
│   ├── 02_sales_analysis.sql
│   ├── 03_product_seller_analysis.sql
│   └── 04_customer_analysis.sql
│
├── powerbi/
│
├── visualizations/
│
└── README.md

Analysis

1. Data Exploration - Python

- Data quality and missing values
- Sales and product categories
- Delivery performance
- Customer reviews
- Payment methods
- Geographic distribution of sales
- Seller performance

2. Sales Analysis - SQL Server

- Monthly orders and revenue
- Average Order Value (AOV)
- Month-over-month revenue changes
- Year-over-year revenue changes
- Top product categories by revenue growth

3. Product & Seller Analysis - SQL Server

- Revenue by product category
- Category contribution to total revenue
- Category revenue ranking
- Year-over-year category performance
- Seller revenue share and cumulative contribution

4. Customer analysis - SQL Server

- Customer revenue and AOV
- Customer retention
- Customer value analysis
- Customer segmentation
- RFM analysis (Recency, Frequency, Monetary)

Key Business Insights

Product Categories

- Top 5 product categories generate about 40.29% of total revenue
- Only 17 out of 71 categories account for more than 80% of revenue

Delivery Performance

- 91.89% of orders were delivered before the estimated date
- 6.77% were delivered late
- Customers whose orders arrived late gave significantly lower average ratings (2.27) than customers whose orders arrived early (4.29)

Payments

- Credit cards account for approximately 73.92% of payment records
- Boleto accounts for about 19.04%

Geographic Distribution

- Sao Paulo, Rio de Janeiro and Minas Gerais generate approximately 62.53% od total revenue
- Top 5 states accounts for about 73.18% of revenue

Seller Performance

- 130 out of 3095 sellers generate approximately 50% of total seller revenue

Customer Segmentation

- Hibernating: 38.84% of customers and 38.29% of revenue
- Potential Loyalists: 22.68% of customers and 33.82% of revenue
- Big Spenders: 7.42% of customers and 13.06% of revenue