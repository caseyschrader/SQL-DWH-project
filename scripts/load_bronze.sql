/*
Create the procedure bronze.load_bronze.

It empties the six bronze tables and reloads them from the CRM and ERP CSV
files. Everything runs in one transaction, so if any file fails to load, the
tables keep the data they had before.

Run scripts/dwh_init.sql and scripts/tables_creation first, then this script.

Usage (pass the full path of your datasets folder):
	EXEC bronze.load_bronze @datasets_path = N'C:\path\to\SQL-DWH-project\datasets';

SQL Server reads the files itself, so the path must exist on the machine that
runs SQL Server. Connect with Windows Authentication so that the files are read
with your own permissions. With a SQL login, the SQL Server service account
needs read access to the folder instead.
*/

USE DataWarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze
	@datasets_path NVARCHAR(400)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	DECLARE
		@table_name NVARCHAR(100),
		@file_path  NVARCHAR(500),
		@sql        NVARCHAR(MAX),
		@rows       INT,
		@step       INT = 1,
		@started_at DATETIME2 = SYSDATETIME();

	DECLARE @files TABLE (
		step       INT PRIMARY KEY,
		table_name NVARCHAR(100),
		file_name  NVARCHAR(100)
	);

	INSERT INTO @files (step, table_name, file_name)
	VALUES
		(1, N'bronze.crm_cust_info',     N'source_crm\cust_info.csv'),
		(2, N'bronze.crm_prd_info',      N'source_crm\prd_info.csv'),
		(3, N'bronze.crm_sales_details', N'source_crm\sales_details.csv'),
		(4, N'bronze.erp_cust_az12',     N'source_erp\CUST_AZ12.csv'),
		(5, N'bronze.erp_loc_a101',      N'source_erp\LOC_A101.csv'),
		(6, N'bronze.erp_px_cat_g1v2',   N'source_erp\PX_CAT_G1V2.csv');

	-- Accept the folder with or without a trailing backslash
	IF RIGHT(@datasets_path, 1) <> N'\'
		SET @datasets_path = @datasets_path + N'\';

	BEGIN TRY
		BEGIN TRANSACTION;

		WHILE @step <= 6
		BEGIN
			SELECT
				@table_name = table_name,
				@file_path  = @datasets_path + file_name
			FROM @files
			WHERE step = @step;

			-- BULK INSERT only accepts a literal path, so the statement is built as text.
			--   CODEPAGE 65001  the files are UTF-8 (names such as "José")
			--   ROWTERMINATOR   the files use Windows line endings (CR LF)
			--   MAXERRORS 0     fail on the first bad row; the default skips up to 10 silently
			SET @sql = N'
				TRUNCATE TABLE ' + @table_name + N';
				BULK INSERT ' + @table_name + N'
				FROM ''' + REPLACE(@file_path, N'''', N'''''') + N'''
				WITH (
					FIRSTROW = 2,
					FIELDTERMINATOR = '','',
					ROWTERMINATOR = ''0x0d0a'',
					CODEPAGE = ''65001'',
					MAXERRORS = 0,
					TABLOCK
				);
				SET @rows = @@ROWCOUNT;';

			EXEC sp_executesql @sql, N'@rows INT OUTPUT', @rows = @rows OUTPUT;

			PRINT CONCAT(@table_name, N': ', @rows, N' rows loaded');

			SET @step += 1;
		END;

		COMMIT TRANSACTION;

		PRINT CONCAT(N'Bronze load finished in ', DATEDIFF(MILLISECOND, @started_at, SYSDATETIME()), N' ms');
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;

		PRINT CONCAT(N'Bronze load failed on ', @table_name, N' (', @file_path, N'). No tables were changed.');
		THROW;
	END CATCH;
END;
GO
