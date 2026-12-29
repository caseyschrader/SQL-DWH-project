USE DataWarehouse;
GO

-- Compare table row counts to the CSV files
SELECT 'crm_cust_info' AS table_name, 18494 AS expected_rows, COUNT(*) AS actual_rows FROM bronze.crm_cust_info
UNION ALL
SELECT 'crm_prd_info', 397, COUNT(*) FROM bronze.crm_prd_info
UNION ALL
SELECT 'crm_sales_details', 60398, COUNT(*) FROM bronze.crm_sales_details
UNION ALL
SELECT 'erp_cust_az12', 18484, COUNT(*) FROM bronze.erp_cust_az12
UNION ALL
SELECT 'erp_loc_a101', 18484, COUNT(*) FROM bronze.erp_loc_a101
UNION ALL
SELECT 'erp_px_cat_g1v2', 37, COUNT(*) FROM bronze.erp_px_cat_g1v2;
