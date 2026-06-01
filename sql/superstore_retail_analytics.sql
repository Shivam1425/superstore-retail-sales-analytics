/* =========================================================
   PROJECT: Superstore Retail Sales Analytics
   AUTHOR: Shivam Kumar
   SQL DIALECT: MySQL 8.0+
   DATASET: data/Final_superstore_mysql.csv

   Notes:
   - This script uses the MySQL-friendly CSV exported by the notebook.
   - The CSV headers are snake_case and match the table columns below.
   - If LOAD DATA LOCAL INFILE is disabled in your MySQL setup, enable
     local_infile or import the same CSV using MySQL Workbench's Table
     Data Import Wizard.
========================================================= */

/* =========================================================
   0. DATABASE AND TABLE SETUP
========================================================= */

CREATE DATABASE IF NOT EXISTS superstore_retail_analytics;
USE superstore_retail_analytics;

DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
    row_id INT NOT NULL,
    order_id VARCHAR(30) NOT NULL,
    order_date DATE NOT NULL,
    ship_date DATE NOT NULL,
    ship_mode VARCHAR(50),
    customer_id VARCHAR(30) NOT NULL,
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    country VARCHAR(50),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    region VARCHAR(50),
    product_id VARCHAR(50),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name VARCHAR(255),
    sales DECIMAL(15,4),
    quantity INT,
    discount DECIMAL(10,4),
    profit DECIMAL(15,4),
    profit_margin DECIMAL(12,6),
    sales_per_unit DECIMAL(15,4),
    gross_sales_estimated DECIMAL(15,4),
    estimated_discount_amount DECIMAL(15,4),
    order_total DECIMAL(15,4),
    clv DECIMAL(15,4),
    delivery_days INT,
    profit_type VARCHAR(30),
    discount_level VARCHAR(30),
    customer_segment VARCHAR(30),
    PRIMARY KEY (row_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

/* =========================================================
   1. IMPORT CLEANED CSV

   Update the path below if MySQL cannot find the relative path.
   Example Windows path:
   'D:/Data Science and Analytics with Gen AI/PROJECT SECTION/PYTHON+SQL+EXCEL PIPELINE/Project/Superstore data analysis/data/Final_superstore_mysql.csv'
========================================================= */
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE 'D:/Data Science and Analytics with Gen AI/PROJECT SECTION/PYTHON+SQL+EXCEL PIPELINE/Project/Superstore data analysis/data/Final_superstore_mysql.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    row_id,
    order_id,
    order_date,
    ship_date,
    ship_mode,
    customer_id,
    customer_name,
    segment,
    country,
    city,
    state,
    postal_code,
    region,
    product_id,
    category,
    sub_category,
    product_name,
    sales,
    quantity,
    discount,
    profit,
    profit_margin,
    sales_per_unit,
    gross_sales_estimated,
    estimated_discount_amount,
    order_total,
    clv,
    delivery_days,
    profit_type,
    discount_level,
    customer_segment
);

CREATE INDEX idx_orders_customer_id ON orders (customer_id);
CREATE INDEX idx_orders_order_id ON orders (order_id);
CREATE INDEX idx_orders_category ON orders (category, sub_category);
CREATE INDEX idx_orders_discount_level ON orders (discount_level);
CREATE INDEX idx_orders_region ON orders (region);

/* =========================================================
   2. DATA QUALITY CHECKS
========================================================= */

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(CASE WHEN sales <= 0 THEN 1 ELSE 0 END) AS non_positive_sales_rows,
    SUM(CASE WHEN delivery_days < 0 THEN 1 ELSE 0 END) AS negative_delivery_rows
FROM orders;

-- Insight:
-- This confirms whether the imported table has the expected number of rows,
-- orders, and customers. It also checks for sales or delivery values that
-- would create problems in later analysis.
--
-- Recommendation:
-- Run this check after every CSV import before trusting the dashboard or
-- business queries.

SELECT
    COUNT(*) AS duplicate_row_id_count
FROM (
    SELECT row_id
    FROM orders
    GROUP BY row_id
    HAVING COUNT(*) > 1
) duplicate_rows;

-- Insight:
-- A duplicate row_id would mean the same transaction row has been imported
-- more than once.
--
-- Recommendation:
-- Keep row_id unique so sales and profit totals are not inflated.

/* =========================================================
   3. OVERALL BUSINESS PERFORMANCE SUMMARY
========================================================= */

SELECT
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0), 4) AS weighted_profit_margin,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders;

-- Insight:
-- The business is profitable overall, but the weighted profit margin shows
-- that only a part of sales becomes profit.
--
-- Recommendation:
-- Use this KPI block as the starting point for the dashboard and then break
-- performance down by discount, product, customer, and region.

/* =========================================================
   4. WHICH CUSTOMER SEGMENTS GENERATE THE HIGHEST VALUE?

   CLV is stored on every transaction row, so customer-level analysis
   must aggregate to one row per customer before segment totals.
========================================================= */

WITH customer_level AS (
    SELECT
        customer_id,
        MAX(customer_name) AS customer_name,
        MAX(customer_segment) AS customer_segment,
        SUM(sales) AS historical_customer_sales,
        SUM(profit) AS customer_profit
    FROM orders
    GROUP BY customer_id
)
SELECT
    customer_segment,
    COUNT(*) AS customers,
    ROUND(SUM(historical_customer_sales), 2) AS total_customer_sales_value,
    ROUND(AVG(historical_customer_sales), 2) AS avg_customer_sales_value,
    ROUND(SUM(customer_profit), 2) AS total_customer_profit
FROM customer_level
GROUP BY customer_segment
ORDER BY avg_customer_sales_value DESC;

-- Insight:
-- High-value customers generate higher average historical sales, but this
-- should be checked with profit too because revenue alone can hide losses.
--
-- Recommendation:
-- Use high-value customer groups for retention and targeted offers, but avoid
-- giving broad discounts without checking profit impact.

/* =========================================================
   5. WHICH CATEGORIES HAVE SALES BUT WEAK PROFITABILITY?
========================================================= */

SELECT
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0), 4) AS weighted_profit_margin
FROM orders
GROUP BY category, sub_category
ORDER BY weighted_profit_margin ASC;

-- Insight:
-- Some sub-categories can have strong sales but weak or negative margins.
-- This means sales volume alone is not enough to judge performance.
--
-- Recommendation:
-- Review low-margin sub-categories for pricing, discounting, and product cost
-- issues before pushing more sales volume.

/* =========================================================
   6. HOW DO DISCOUNT LEVELS IMPACT PROFITABILITY?
========================================================= */

SELECT
    discount_level,
    COUNT(*) AS row_count,
    ROUND(SUM(gross_sales_estimated), 2) AS estimated_gross_sales,
    ROUND(SUM(estimated_discount_amount), 2) AS estimated_discount_amount,
    ROUND(SUM(sales), 2) AS net_revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0), 4) AS weighted_profit_margin
FROM orders
GROUP BY discount_level
ORDER BY
    FIELD(discount_level, 'No Discount', 'Low', 'Medium', 'High');

-- Insight:
-- No-discount and low-discount orders are much healthier than medium and
-- high-discount orders. Higher discounting is strongly connected with lower
-- profitability in this dataset.
--
-- Recommendation:
-- Control medium and high discounts, especially where they repeatedly create
-- losses instead of profitable sales.

/* =========================================================
   7. WHICH DISCOUNT AND PRODUCT COMBINATIONS CREATE LOSSES?
========================================================= */

SELECT
    discount_level,
    sub_category,
    COUNT(*) AS loss_rows,
    ROUND(SUM(sales), 2) AS loss_row_revenue,
    ROUND(SUM(profit), 2) AS total_loss
FROM orders
WHERE profit < 0
GROUP BY discount_level, sub_category
ORDER BY total_loss ASC;

-- Insight:
-- Losses are concentrated in specific discount and sub-category combinations
-- instead of being spread evenly across the whole business.
--
-- Recommendation:
-- Start loss reduction from the worst combinations first, because broad
-- changes may affect profitable products unnecessarily.

/* =========================================================
   8. ARE ALL CUSTOMER VALUE SEGMENTS EQUALLY PROFITABLE?
========================================================= */

SELECT
    customer_segment,
    COUNT(DISTINCT customer_id) AS customers,
    COUNT(*) AS row_count,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0), 4) AS weighted_profit_margin
FROM orders
GROUP BY customer_segment
ORDER BY weighted_profit_margin ASC;

-- Insight:
-- Customer value segments can differ in both revenue and profitability.
-- A high-sales segment is not automatically the best segment if margins are weak.
--
-- Recommendation:
-- Compare sales and weighted profit margin together before deciding which
-- customer group should receive offers or extra attention.

/* =========================================================
   9. DOES DELIVERY SPEED AFFECT PROFITABILITY?
========================================================= */

SELECT
    delivery_days,
    COUNT(*) AS row_count,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0), 4) AS weighted_profit_margin,
    ROUND(AVG(profit), 2) AS avg_profit_per_row
FROM orders
GROUP BY delivery_days
ORDER BY delivery_days;

-- Insight:
-- Profitability changes across delivery-day groups, but this dataset does not
-- include shipping cost, so the result should be treated as directional.
--
-- Recommendation:
-- Add shipping cost data in a future version before making final decisions
-- about delivery speed and profitability.

/* =========================================================
   10. WHO ARE THE TOP 20 PERCENT CUSTOMERS BY SALES?
========================================================= */

WITH customer_summary AS (
    SELECT
        customer_id,
        MAX(customer_name) AS customer_name,
        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit
    FROM orders
    GROUP BY customer_id
),
ranked_customers AS (
    SELECT
        customer_id,
        customer_name,
        total_sales,
        total_profit,
        ROW_NUMBER() OVER (ORDER BY total_sales DESC) AS rank_num,
        COUNT(*) OVER () AS total_customers
    FROM customer_summary
)
SELECT
    customer_id,
    customer_name,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    rank_num
FROM ranked_customers
WHERE rank_num <= CEIL(0.2 * total_customers)
ORDER BY rank_num;

-- Insight:
-- A smaller group of customers contributes a large share of sales, which is
-- useful for understanding customer concentration.
--
-- Recommendation:
-- Treat top customers as a retention priority, but still monitor whether
-- their orders are profitable after discounts.

/* =========================================================
   11. WHAT IS THE DISTRIBUTION OF PROFIT TYPES?
========================================================= */

WITH profit_distribution AS (
    SELECT
        profit_type,
        COUNT(*) AS row_count,
        SUM(sales) AS revenue,
        SUM(profit) AS profit
    FROM orders
    GROUP BY profit_type
)
SELECT
    profit_type,
    row_count,
    ROUND(row_count * 100.0 / SUM(row_count) OVER (), 2) AS row_share_percent,
    ROUND(revenue, 2) AS revenue,
    ROUND(profit, 2) AS profit
FROM profit_distribution
ORDER BY profit ASC;

-- Insight:
-- The profit/loss split shows how much of the transaction base is creating
-- profit versus reducing overall business performance.
--
-- Recommendation:
-- Track the share of loss-making rows as a regular KPI, not just total profit.

/* =========================================================
   12. WHICH REGIONS ARE UNDERPERFORMING?
========================================================= */

SELECT
    region,
    COUNT(*) AS row_count,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0), 4) AS weighted_profit_margin
FROM orders
GROUP BY region
ORDER BY weighted_profit_margin ASC;

-- Insight:
-- Regional profitability is not equal. A region can have meaningful sales but
-- still underperform when margin is considered.
--
-- Recommendation:
-- Study weaker regions separately for discount strategy, product mix, and
-- customer behavior.

/* =========================================================
   13. WHICH PRODUCTS CONSISTENTLY GENERATE LOSSES?
========================================================= */

SELECT
    product_name,
    sub_category,
    ROUND(SUM(sales), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0), 4) AS weighted_profit_margin
FROM orders
GROUP BY product_id, product_name, sub_category
HAVING SUM(profit) < 0
ORDER BY profit ASC;

-- Insight:
-- Some products remain loss-making even after combining all their sales rows.
-- These products directly reduce total profit.
--
-- Recommendation:
-- Review these products for pricing changes, discount limits, supplier cost
-- issues, or removal from future promotions.

/* =========================================================
   14. FINAL BUSINESS INSIGHTS
========================================================= */

-- 1. Sales alone cannot explain business performance because profit margin changes across segments and products.
-- 2. Discounting is strongly linked with weak profitability, especially medium and high discount levels.
-- 3. Losses are concentrated in specific sub-categories and product/discount combinations.
-- 4. Top customers contribute a large share of sales and should be retained carefully.
-- 5. Regional analysis helps identify where product mix and discount behavior may need review.
-- 6. Customer value segmentation is useful, but this project uses historical sales value, not predictive CLV.

/* =========================================================
   15. FINAL BUSINESS RECOMMENDATIONS
========================================================= */

-- 1. Reduce high discounts in sub-categories where losses are repeated.
-- 2. Review loss-making products before giving further promotions.
-- 3. Focus more on profitable customer segments and high-value repeat customers.
-- 4. Track weighted profit margin with sales in every dashboard.
-- 5. Study underperforming regions separately to understand product mix and discount issues.
-- 6. Add product cost, shipping cost, returns, and marketing spend for deeper profitability analysis.
