USE DataWarehouse;
GO

-- Each query should return no rows

-- Duplicate customers
SELECT customer_id, COUNT(*) AS row_count
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Duplicate products
SELECT product_number, COUNT(*) AS row_count
FROM gold.dim_products
GROUP BY product_number
HAVING COUNT(*) > 1;

-- Sales with no matching customer or product
SELECT *
FROM gold.fact_sales
WHERE customer_key IS NULL OR product_key IS NULL;

-- Total sales or row count different from silver
SELECT s.total_rows AS silver_rows, g.total_rows AS gold_rows, s.total_sales AS silver_sales, g.total_sales AS gold_sales
FROM (SELECT COUNT(*) AS total_rows, SUM(sls_sales) AS total_sales FROM silver.crm_sales_details) s
CROSS JOIN (SELECT COUNT(*) AS total_rows, SUM(sales_amount) AS total_sales FROM gold.fact_sales) g
WHERE s.total_rows != g.total_rows OR s.total_sales != g.total_sales;
