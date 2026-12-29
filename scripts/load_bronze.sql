USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	-- CRM tables
	TRUNCATE TABLE bronze.crm_cust_info;
	BULK INSERT bronze.crm_cust_info
	FROM 'C:\Users\kc\Documents\code_projects\sql_dwh_project\SQL-DWH-project\datasets\source_crm\cust_info.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		CODEPAGE = '65001',
		MAXERRORS = 0
	);

	TRUNCATE TABLE bronze.crm_prd_info;
	BULK INSERT bronze.crm_prd_info
	FROM 'C:\Users\kc\Documents\code_projects\sql_dwh_project\SQL-DWH-project\datasets\source_crm\prd_info.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		CODEPAGE = '65001',
		MAXERRORS = 0
	);

	TRUNCATE TABLE bronze.crm_sales_details;
	BULK INSERT bronze.crm_sales_details
	FROM 'C:\Users\kc\Documents\code_projects\sql_dwh_project\SQL-DWH-project\datasets\source_crm\sales_details.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		CODEPAGE = '65001',
		MAXERRORS = 0
	);

	-- ERP tables
	TRUNCATE TABLE bronze.erp_cust_az12;
	BULK INSERT bronze.erp_cust_az12
	FROM 'C:\Users\kc\Documents\code_projects\sql_dwh_project\SQL-DWH-project\datasets\source_erp\CUST_AZ12.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		CODEPAGE = '65001',
		MAXERRORS = 0
	);

	TRUNCATE TABLE bronze.erp_loc_a101;
	BULK INSERT bronze.erp_loc_a101
	FROM 'C:\Users\kc\Documents\code_projects\sql_dwh_project\SQL-DWH-project\datasets\source_erp\LOC_A101.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		CODEPAGE = '65001',
		MAXERRORS = 0
	);

	TRUNCATE TABLE bronze.erp_px_cat_g1v2;
	BULK INSERT bronze.erp_px_cat_g1v2
	FROM 'C:\Users\kc\Documents\code_projects\sql_dwh_project\SQL-DWH-project\datasets\source_erp\PX_CAT_G1V2.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		CODEPAGE = '65001',
		MAXERRORS = 0
	);
END;
GO
