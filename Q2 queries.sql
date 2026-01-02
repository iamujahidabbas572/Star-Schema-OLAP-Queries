
-- Create DB and use it
CREATE DATABASE IF NOT EXISTS edulearn_dw CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE edulearn_dw;



CREATE TABLE dim_customer (
  customer_id   INT PRIMARY KEY,
  customer_name VARCHAR(200) NOT NULL,
  email         VARCHAR(200),
  country       VARCHAR(100),
  city          VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE dim_time (
  time_id  INT PRIMARY KEY,
  date_dt  DATE NOT NULL,
  month    INT,
  quarter  INT,
  year     INT,
  day_name VARCHAR(20)
) ENGINE=InnoDB;

CREATE TABLE dim_store (
  store_id   INT PRIMARY KEY,
  store_name VARCHAR(200) NOT NULL,
  city       VARCHAR(100),
  region     VARCHAR(100),
  store_type VARCHAR(50)
) ENGINE=InnoDB;

CREATE TABLE dim_payment (
  payment_id   INT PRIMARY KEY,
  payment_type VARCHAR(100),
  provider     VARCHAR(100)
) ENGINE=InnoDB;

-- Fact table
CREATE TABLE fact_sales (
  sale_id      INT AUTO_INCREMENT PRIMARY KEY,
  product_id   INT NOT NULL,
  customer_id  INT NOT NULL,
  time_id      INT NOT NULL,
  store_id     INT NOT NULL,
  payment_id   INT NOT NULL,
  quantity     INT NOT NULL DEFAULT 1,
  sales_amount DECIMAL(12,2) NOT NULL,
  created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_product (product_id),
  INDEX idx_customer (customer_id),
  INDEX idx_time (time_id),
  INDEX idx_store (store_id),
  INDEX idx_payment (payment_id),
  CONSTRAINT fk_fact_product FOREIGN KEY (product_id) REFERENCES dim_product(product_id),
  CONSTRAINT fk_fact_customer FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id),
  CONSTRAINT fk_fact_time FOREIGN KEY (time_id) REFERENCES dim_time(time_id),
  CONSTRAINT fk_fact_store FOREIGN KEY (store_id) REFERENCES dim_store(store_id),
  CONSTRAINT fk_fact_payment FOREIGN KEY (payment_id) REFERENCES dim_payment(payment_id)
) ENGINE=InnoDB;

-- DIM: product
INSERT INTO dim_product (product_id, product_name, category, brand, price) VALUES
(1, 'iPhone 15', 'Electronics', 'Apple', 1099.99),
(2, 'Samsung Galaxy', 'Electronics', 'Samsung', 899.99),
(3, 'Office Desk', 'Furniture', 'IKEA', 299.99),
(4, 'Gaming Chair', 'Furniture', 'Racer', 199.99),
(5, 'Coffee Maker', 'Home Appliances', 'Philips', 149.99);

-- DIM: customer
INSERT INTO dim_customer (customer_id, customer_name, email, country, city) VALUES
(1, 'Alice Johnson', 'alice@email.com', 'USA', 'New York'),
(2, 'Bob Smith', 'bob@email.com', 'UK', 'London'),
(3, 'Carlos Ruiz', 'carlos@email.com', 'Spain', 'Madrid'),
(4, 'Wei Zhang', 'wei@email.com', 'China', 'Beijing'),
(5, 'Emma Wilson', 'emma@email.com', 'Australia', 'Sydney');

-- DIM: time
INSERT INTO dim_time (time_id, date_dt, month, quarter, year, day_name) VALUES
(1, '2024-01-15', 1, 1, 2024, 'Monday'),
(2, '2024-01-16', 1, 1, 2024, 'Tuesday'),
(3, '2024-01-17', 1, 1, 2024, 'Wednesday'),
(4, '2024-02-10', 2, 1, 2024, 'Saturday'),
(5, '2024-03-20', 3, 1, 2024, 'Wednesday');

-- DIM: store
INSERT INTO dim_store (store_id, store_name, city, region, store_type) VALUES
(1, 'NYC Flagship', 'New York', 'North America', 'Premium'),
(2, 'London Central', 'London', 'Europe', 'Standard'),
(3, 'Madrid Plaza', 'Madrid', 'Europe', 'Premium'),
(4, 'Beijing Mall', 'Beijing', 'Asia', 'Standard'),
(5, 'Sydney Opera', 'Sydney', 'Australia', 'Premium');

-- DIM: payment
INSERT INTO dim_payment (payment_id, payment_type, provider) VALUES
(1, 'Credit Card', 'Visa'),
(2, 'Digital Wallet', 'PayPal'),
(3, 'Bank Transfer', 'Wire'),
(4, 'Credit Card', 'MasterCard'),
(5, 'Buy Now Pay Later', 'Klarna');

INSERT INTO fact_sales (product_id, customer_id, time_id, store_id, payment_id, quantity, sales_amount) VALUES
(1, 1, 1, 1, 1, 1, 1099.99),
(2, 2, 2, 2, 4, 1, 899.99),
(3, 3, 3, 3, 2, 1, 299.99),
(4, 4, 4, 4, 3, 2, 399.98),
(5, 5, 5, 5, 5, 1, 149.99),
(1, 2, 4, 3, 1, 1, 1099.99),
(2, 3, 4, 3, 1, 2, 1799.98),
(1, 1, 2, 1, 4, 1, 1099.99),
(3, 5, 1, 2, 2, 1, 299.99),
(5, 1, 4, 3, 1, 3, 449.97),
(2, 4, 1, 1, 1, 1, 899.99),
(4, 2, 2, 2, 3, 1, 199.99);

-- Queries
-- Total sales amount for all Electronics products only
SELECT p.category, SUM(f.sales_amount) AS total_sales
FROM fact_sales f
JOIN dim_product p USING (product_id)
WHERE p.category = 'Electronics'
GROUP BY p.category;

-- Sales details for Premium stores in Europe using Credit Card payments
SELECT f.sale_id, p.product_name, p.category, p.brand,
       c.customer_name, c.country AS customer_country,
       t.date_dt, s.store_name, s.region, s.store_type,
       pm.payment_type, pm.provider, f.quantity, f.sales_amount
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
JOIN dim_customer c ON f.customer_id = c.customer_id
JOIN dim_time t ON f.time_id = t.time_id
JOIN dim_store s ON f.store_id = s.store_id
JOIN dim_payment pm ON f.payment_id = pm.payment_id
WHERE s.region = 'Europe'
  AND s.store_type = 'Premium'
  AND pm.payment_type = 'Credit Card'
ORDER BY t.date_dt;

-- 3) Sales summary: Category → Brand → Grand Total using ROLLUP
SELECT
  COALESCE(p.category, '<<ALL Categories>>') AS category,
  COALESCE(p.brand, '<<ALL Brands>>') AS brand,
  SUM(f.sales_amount) AS total_sales
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category, p.brand WITH ROLLUP
HAVING NOT (p.category IS NULL AND p.brand IS NOT NULL)  -- Hide the "subtotals by brand w/o category" artifact
ORDER BY
  CASE WHEN p.category IS NULL THEN 2 ELSE 1 END,
  p.category,
  p.brand;
  
  -- 4) Show total sales by Product Category, then drill down to individual products in Electronics
  -- Category totals:
  SELECT p.category, SUM(f.sales_amount) AS total_sales
FROM fact_sales f JOIN dim_product p USING (product_id)
GROUP BY p.category
ORDER BY total_sales DESC;

-- Drill down into Electronics:
SELECT p.product_id, p.product_name, p.brand,
       SUM(f.sales_amount) AS total_sales, SUM(f.quantity) AS qty_sold
FROM fact_sales f JOIN dim_product p USING (product_id)
WHERE p.category = 'Electronics'
GROUP BY p.product_id, p.product_name, p.brand
ORDER BY total_sales DESC;

-- 5) Pivot table: Product Category rows × Payment Type columns (conditional aggregation)
SELECT
  p.category,
  SUM(CASE WHEN pm.payment_type = 'Credit Card' THEN f.sales_amount ELSE 0 END)    AS credit_card_sales,
  SUM(CASE WHEN pm.payment_type = 'Digital Wallet' THEN f.sales_amount ELSE 0 END)  AS digital_wallet_sales,
  SUM(CASE WHEN pm.payment_type = 'Bank Transfer' THEN f.sales_amount ELSE 0 END)   AS bank_transfer_sales,
  SUM(CASE WHEN pm.payment_type = 'Buy Now Pay Later' THEN f.sales_amount ELSE 0 END) AS bnpl_sales,
  SUM(f.sales_amount) AS total_sales
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
JOIN dim_payment pm ON f.payment_id = pm.payment_id
GROUP BY p.category
ORDER BY total_sales DESC;

-- 6) All possible combinations of sales by Customer Country, Store Region, Product Category — emulate CUBE via UNION ALL
SELECT c.country, s.region, p.category, SUM(f.sales_amount) AS total_sales, 'country|region|category' AS grp
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
JOIN dim_store s ON f.store_id = s.store_id
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY c.country, s.region, p.category

UNION ALL

SELECT NULL, NULL, NULL, SUM(f.sales_amount) AS total_sales, 'grand_total' AS grp
FROM fact_sales f;

SELECT c.country, s.region, NULL AS category, SUM(f.sales_amount) AS total_sales, 'country|region' AS grp
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
JOIN dim_store s ON f.store_id = s.store_id
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY c.country, s.region

UNION ALL

SELECT NULL, NULL, NULL, SUM(f.sales_amount) AS total_sales, 'grand_total' AS grp
FROM fact_sales f;

SELECT c.country, NULL AS region, p.category, SUM(f.sales_amount) AS total_sales, 'country|category' AS grp
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
JOIN dim_store s ON f.store_id = s.store_id
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY c.country, p.category

UNION ALL

SELECT NULL, NULL, NULL, SUM(f.sales_amount) AS total_sales, 'grand_total' AS grp
FROM fact_sales f;

SELECT NULL AS country, s.region, p.category, SUM(f.sales_amount) AS total_sales, 'region|category' AS grp
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
JOIN dim_store s ON f.store_id = s.store_id
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY s.region, p.category

UNION ALL

SELECT NULL, NULL, NULL, SUM(f.sales_amount) AS total_sales, 'grand_total' AS grp
FROM fact_sales f;

SELECT c.country, NULL, NULL, SUM(f.sales_amount) AS total_sales, 'country' AS grp
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
GROUP BY c.country

UNION ALL

SELECT NULL, NULL, NULL, SUM(f.sales_amount) AS total_sales, 'grand_total' AS grp
FROM fact_sales f;

SELECT NULL, s.region, NULL, SUM(f.sales_amount) AS total_sales, 'region' AS grp
FROM fact_sales f
JOIN dim_store s ON f.store_id = s.store_id
GROUP BY s.region

UNION ALL

SELECT NULL, NULL, NULL, SUM(f.sales_amount) AS total_sales, 'grand_total' AS grp
FROM fact_sales f;

SELECT NULL, NULL, p.category, SUM(f.sales_amount) AS total_sales, 'category' AS grp
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category

UNION ALL

SELECT NULL, NULL, NULL, SUM(f.sales_amount) AS total_sales, 'grand_total' AS grp
FROM fact_sales f;

-- comparison
-- 7) Compare total sales between January 2024 and February 2024
SELECT t.year, t.month, SUM(f.sales_amount) AS total_sales
FROM fact_sales f
JOIN dim_time t ON f.time_id = t.time_id
WHERE t.year = 2024 AND t.month IN (1,2)
GROUP BY t.year, t.month
ORDER BY t.month;

-- 7) Difference and percent change with one query (Jan → Feb):
SELECT
  jan.total_sales AS jan_sales,
  feb.total_sales AS feb_sales,
  (feb.total_sales - jan.total_sales) AS diff,
  CASE WHEN jan.total_sales = 0 THEN NULL
       ELSE ROUND( (feb.total_sales - jan.total_sales) * 100.0 / jan.total_sales, 2) END AS pct_change
FROM
  (SELECT SUM(f.sales_amount) AS total_sales FROM fact_sales f JOIN dim_time t ON f.time_id = t.time_id WHERE t.year=2024 AND t.month=1) jan,
  (SELECT SUM(f.sales_amount) AS total_sales FROM fact_sales f JOIN dim_time t ON f.time_id = t.time_id WHERE t.year=2024 AND t.month=2) feb;

-- 8) Top 3 products by total sales amount across all dimensions
SELECT p.product_id, p.product_name, p.brand, SUM(f.sales_amount) AS total_sales
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.brand
ORDER BY total_sales DESC
LIMIT 3;



