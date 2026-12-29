USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
	-- Customers: keep the latest row for each customer
	TRUNCATE TABLE silver.crm_cust_info;
	INSERT INTO silver.crm_cust_info (cst_id, cst_key, cst_firstname, cst_lastname, cst_marital_status, cst_gndr, cst_create_date)
	SELECT
		cst_id,
		cst_key,
		TRIM(cst_firstname),
		TRIM(cst_lastname),
		CASE TRIM(cst_marital_status)
			WHEN 'S' THEN 'Single'
			WHEN 'M' THEN 'Married'
			ELSE 'n/a'
		END,
		CASE TRIM(cst_gndr)
			WHEN 'F' THEN 'Female'
			WHEN 'M' THEN 'Male'
			ELSE 'n/a'
		END,
		cst_create_date
	FROM (
		SELECT *, ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS rn
		FROM bronze.crm_cust_info
		WHERE cst_id IS NOT NULL
	) t
	WHERE rn = 1;

	-- Products: the first 5 characters of prd_key are the category id
	TRUNCATE TABLE silver.crm_prd_info;
	INSERT INTO silver.crm_prd_info (prd_id, cat_id, prd_key, prd_nm, prd_cost, prd_line, prd_start_dt, prd_end_dt)
	SELECT
		prd_id,
		REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_'),
		SUBSTRING(prd_key, 7, LEN(prd_key)),
		TRIM(prd_nm),
		prd_cost,
		CASE TRIM(prd_line)
			WHEN 'M' THEN 'Mountain'
			WHEN 'R' THEN 'Road'
			WHEN 'S' THEN 'Other Sales'
			WHEN 'T' THEN 'Touring'
			ELSE 'n/a'
		END,
		prd_start_dt,
		-- end dates in the source are before the start dates, so use the day before the next start date
		DATEADD(DAY, -1, LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt))
	FROM bronze.crm_prd_info;

	-- Sales: sales should equal quantity * price
	TRUNCATE TABLE silver.crm_sales_details;
	INSERT INTO silver.crm_sales_details (sls_ord_num, sls_prd_key, sls_cust_id, sls_order_dt, sls_ship_dt, sls_due_dt, sls_sales, sls_quantity, sls_price)
	SELECT
		sls_ord_num,
		sls_prd_key,
		sls_cust_id,
		CASE WHEN LEN(sls_order_dt) = 8 THEN CAST(CAST(sls_order_dt AS VARCHAR(8)) AS DATE) END,
		CAST(CAST(sls_ship_dt AS VARCHAR(8)) AS DATE),
		CAST(CAST(sls_due_dt AS VARCHAR(8)) AS DATE),
		CASE
			WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
				THEN sls_quantity * ABS(sls_price)
			ELSE sls_sales
		END,
		sls_quantity,
		CASE
			WHEN sls_price IS NULL THEN sls_sales / sls_quantity
			ELSE ABS(sls_price)
		END
	FROM bronze.crm_sales_details;

	-- ERP customers: remove the NAS prefix so cid matches cst_key
	TRUNCATE TABLE silver.erp_cust_az12;
	INSERT INTO silver.erp_cust_az12 (cid, bdate, gen)
	SELECT
		REPLACE(cid, 'NAS', ''),
		CASE WHEN bdate > GETDATE() THEN NULL ELSE bdate END,
		CASE
			WHEN TRIM(gen) IN ('F', 'Female') THEN 'Female'
			WHEN TRIM(gen) IN ('M', 'Male') THEN 'Male'
			ELSE 'n/a'
		END
	FROM bronze.erp_cust_az12;

	-- ERP locations: remove the dash so cid matches cst_key
	TRUNCATE TABLE silver.erp_loc_a101;
	INSERT INTO silver.erp_loc_a101 (cid, cntry)
	SELECT
		REPLACE(cid, '-', ''),
		CASE
			WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
			WHEN TRIM(cntry) = 'DE' THEN 'Germany'
			WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
			ELSE TRIM(cntry)
		END
	FROM bronze.erp_loc_a101;

	-- Product categories: pedals are CO_PD here but CO_PE in the CRM product keys
	TRUNCATE TABLE silver.erp_px_cat_g1v2;
	INSERT INTO silver.erp_px_cat_g1v2 (id, cat, subcat, maintenance)
	SELECT
		CASE WHEN id = 'CO_PD' THEN 'CO_PE' ELSE id END,
		cat,
		subcat,
		maintenance
	FROM bronze.erp_px_cat_g1v2;
END;
GO
