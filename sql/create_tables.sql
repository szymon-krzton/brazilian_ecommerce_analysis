
-- 1. CUSTOMERS
CREATE TABLE dbo.Customers (
    customer_id              CHAR (32)     NOT NULL,
    customer_unique_id       CHAR (32)     NOT NULL,
    customer_zip_code_prefix CHAR (5)      NOT NULL,
    customer_city            NVARCHAR (50) NOT NULL,
    customer_state           CHAR (2)      NOT NULL,
    CONSTRAINT PK_Customers PRIMARY KEY (customer_id)
);


GO
-- 2. SELLERS
CREATE TABLE dbo.Sellers (
    seller_id              CHAR (32)     NOT NULL,
    seller_zip_code_prefix CHAR (5)      NOT NULL,
    seller_city            NVARCHAR (50) NOT NULL,
    seller_state           CHAR (2)      NOT NULL,
    CONSTRAINT PK_Sellers PRIMARY KEY (seller_id)
);


GO
-- 3. CATEGORIES
CREATE TABLE dbo.Categories (
    product_category_name         NVARCHAR (60) NOT NULL,
    product_category_name_english NVARCHAR (50) NOT NULL,
    CONSTRAINT PK_Categories PRIMARY KEY (product_category_name)
);


GO
-- 4. PRODUCTS
CREATE TABLE dbo.Products (
    product_id                 CHAR (32)       NOT NULL,
    product_category_name      NVARCHAR (60)   NULL,
    product_name_lenght        DECIMAL (12, 2) NULL,
    product_description_lenght DECIMAL (12, 2) NULL,
    product_photos_qty         DECIMAL (12, 2) NULL,
    product_weight_g           DECIMAL (12, 2) NULL,
    product_length_cm          DECIMAL (12, 2) NULL,
    product_height_cm          DECIMAL (12, 2) NULL,
    product_width_cm           DECIMAL (12, 2) NULL,
    CONSTRAINT PK_Products PRIMARY KEY (product_id),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (product_category_name) REFERENCES dbo.Categories (product_category_name)
);


GO
-- 5. ORDERS
CREATE TABLE dbo.Orders (
    order_id                      CHAR (32)     NOT NULL,
    customer_id                   CHAR (32)     NOT NULL,
    order_status                  NVARCHAR (20) NOT NULL,
    order_purchase_timestamp      DATETIME2 (0) NOT NULL,
    order_approved_at             DATETIME2 (0) NULL,
    order_delivered_carrier_date  DATETIME2 (0) NULL,
    order_delivered_customer_date DATETIME2 (0) NULL,
    order_estimated_delivery_date DATETIME2 (0) NOT NULL,
    CONSTRAINT PK_Orders PRIMARY KEY (order_id),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (customer_id) REFERENCES dbo.Customers (customer_id)
);


GO
-- 6. ORDER_ITEMS
CREATE TABLE dbo.Order_Items (
    order_id            CHAR (32)       NOT NULL,
    order_item_id       INT             NOT NULL,
    product_id          CHAR (32)       NOT NULL,
    seller_id           CHAR (32)       NOT NULL,
    shipping_limit_date DATETIME2 (0)   NOT NULL,
    price               DECIMAL (12, 2) NOT NULL,
    freight_value       DECIMAL (12, 2) NOT NULL,
    CONSTRAINT PK_Order_Items PRIMARY KEY (order_id, order_item_id),
    CONSTRAINT FK_Order_Items_Orders FOREIGN KEY (order_id) REFERENCES dbo.Orders (order_id),
    CONSTRAINT FK_Order_Items_Products FOREIGN KEY (product_id) REFERENCES dbo.Products (product_id),
    CONSTRAINT FK_Order_Items_Sellers FOREIGN KEY (seller_id) REFERENCES dbo.Sellers (seller_id)
);


GO
-- 7. PAYMENTS
CREATE TABLE dbo.Payments (
    order_id             CHAR (32)       NOT NULL,
    payment_sequential   INT             NOT NULL,
    payment_type         NVARCHAR (20)   NOT NULL,
    payment_installments INT             NOT NULL,
    payment_value        DECIMAL (12, 2) NOT NULL,
    CONSTRAINT PK_Payments PRIMARY KEY (order_id, payment_sequential),
    CONSTRAINT FK_Payments_Orders FOREIGN KEY (order_id) REFERENCES dbo.Orders (order_id)
);


GO
-- 8. REVIEWS
CREATE TABLE dbo.Reviews (
    review_id               CHAR (32)      NOT NULL,
    order_id                CHAR (32)      NOT NULL,
    review_score            TINYINT        NOT NULL,
    review_comment_title    NVARCHAR (50)  NULL,
    review_comment_message  NVARCHAR (450) NULL,
    review_creation_date    DATETIME2 (0)  NOT NULL,
    review_answer_timestamp DATETIME2 (0)  NOT NULL,
    CONSTRAINT PK_Reviews PRIMARY KEY (review_id, order_id),
    CONSTRAINT FK_Reviews_Orders FOREIGN KEY (order_id) REFERENCES dbo.Orders (order_id),
    CONSTRAINT CK_Reviews_Score CHECK (review_score BETWEEN 1 AND 5)
);