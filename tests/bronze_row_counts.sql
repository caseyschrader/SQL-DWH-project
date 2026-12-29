/*
Compare each bronze table with the number of data rows in its CSV file
(header excluded). Every row should say PASS.

The expected counts were taken from the files directly, so update them if the
source files change.

If crm_cust_info or erp_cust_az12 is one row short, look at the end of its CSV:
the last line has an empty last column and no line break after it, which
BULK INSERT may skip. Adding a line break at the end of the file fixes that.
*/

USE DataWarehouse;
GO

WITH counts AS (
	SELECT 'crm_cust_info' AS table_name, 18494 AS expected_rows, COUNT(*) AS actual_rows FROM bronze.crm_cust_info
	UNION ALL
	SELECT 'crm_prd_info',      397,   COUNT(*) FROM bronze.crm_prd_info
	UNION ALL
	SELECT 'crm_sales_details', 60398, COUNT(*) FROM bronze.crm_sales_details
	UNION ALL
	SELECT 'erp_cust_az12',     18484, COUNT(*) FROM bronze.erp_cust_az12
	UNION ALL
	SELECT 'erp_loc_a101',      18484, COUNT(*) FROM bronze.erp_loc_a101
	UNION ALL
	SELECT 'erp_px_cat_g1v2',   37,    COUNT(*) FROM bronze.erp_px_cat_g1v2
)
SELECT
	table_name,
	expected_rows,
	actual_rows,
	CASE WHEN actual_rows = expected_rows THEN 'PASS' ELSE 'FAIL' END AS result
FROM counts
ORDER BY table_name;
