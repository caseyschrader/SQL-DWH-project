USE DataWarehouse;
GO

-- Each query should return no rows

-- Duplicate or missing customer ids
SELECT cst_id, COUNT(*) AS row_count
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Extra spaces in names
SELECT *
FROM silver.crm_cust_info
WHERE cst_firstname LIKE ' %' OR cst_firstname LIKE '% '
	OR cst_lastname LIKE ' %' OR cst_lastname LIKE '% ';

-- Products that end before they start
SELECT *
FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- Products with no matching category
SELECT *
FROM silver.crm_prd_info
WHERE cat_id NOT IN (SELECT id FROM silver.erp_px_cat_g1v2);

-- Sales that do not equal quantity * price
SELECT *
FROM silver.crm_sales_details
WHERE sls_sales IS NULL OR sls_price IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * sls_price;

-- Orders dated after shipping
SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt;

-- Sales with no matching customer or product
SELECT *
FROM silver.crm_sales_details
WHERE sls_cust_id NOT IN (SELECT cst_id FROM silver.crm_cust_info)
	OR sls_prd_key NOT IN (SELECT prd_key FROM silver.crm_prd_info);

-- ERP customers with no matching CRM customer
SELECT cid
FROM silver.erp_cust_az12
WHERE cid NOT IN (SELECT cst_key FROM silver.crm_cust_info);

SELECT cid
FROM silver.erp_loc_a101
WHERE cid NOT IN (SELECT cst_key FROM silver.crm_cust_info);
