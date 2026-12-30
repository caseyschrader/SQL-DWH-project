# SQL-DWH-project
Building a modern data warehouse with SQL Server.

This is a portfolio project. It takes sales data from two source systems (a CRM and an ERP), cleans it, and turns it into a star schema that is ready for reporting.

## Data flow
The warehouse has three layers:
- **Bronze**: raw data, loaded from the CSV files as is
- **Silver**: cleaned data
- **Gold**: views for reporting

```mermaid
flowchart LR
    subgraph Sources
        CRM[CRM files]
        ERP[ERP files]
    end

    subgraph Bronze
        B1[crm_cust_info]
        B2[crm_prd_info]
        B3[crm_sales_details]
        B4[erp_cust_az12]
        B5[erp_loc_a101]
        B6[erp_px_cat_g1v2]
    end

    subgraph Silver
        S1[crm_cust_info]
        S2[crm_prd_info]
        S3[crm_sales_details]
        S4[erp_cust_az12]
        S5[erp_loc_a101]
        S6[erp_px_cat_g1v2]
    end

    subgraph Gold
        G1[dim_customers]
        G2[dim_products]
        G3[fact_sales]
    end

    CRM --> B1 & B2 & B3
    ERP --> B4 & B5 & B6
    B1 --> S1 --> G1
    B2 --> S2 --> G2
    B3 --> S3 --> G3
    B4 --> S4 --> G1
    B5 --> S5 --> G1
    B6 --> S6 --> G2
    G1 --> G3
    G2 --> G3
```

## Star schema
```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : "customer_key"
    dim_products ||--o{ fact_sales : "product_key"

    dim_customers {
        bigint customer_key PK
        int customer_id
        nvarchar customer_number
        nvarchar first_name
        nvarchar last_name
        nvarchar country
        nvarchar marital_status
        nvarchar gender
        date birthdate
        date create_date
    }

    fact_sales {
        nvarchar order_number
        bigint product_key FK
        bigint customer_key FK
        date order_date
        date shipping_date
        date due_date
        int sales_amount
        int quantity
        int price
    }

    dim_products {
        bigint product_key PK
        int product_id
        nvarchar product_number
        nvarchar product_name
        nvarchar category_id
        nvarchar category
        nvarchar subcategory
        nvarchar maintenance
        int cost
        nvarchar product_line
        date start_date
    }
```

`dim_products` only has the current version of each product.

## Main cleaning steps
- Removed duplicate customers and customers with no id
- Replaced codes with full names (`M` to `Married`, `US` to `United States`)
- Rebuilt product end dates, because they were before the start dates
- Fixed sales that did not equal quantity * price
- Set invalid order dates and future birthdates to NULL
- Matched the customer and category ids between the CRM and ERP

## How to run
You need SQL Server 2017 or later. The CSV files are not in this repo. They go in a `datasets` folder:

```
datasets/
  source_crm/   cust_info.csv, prd_info.csv, sales_details.csv
  source_erp/   CUST_AZ12.csv, LOC_A101.csv, PX_CAT_G1V2.csv
```

1. Run `scripts/dwh_init.sql` to create the database. This drops `DataWarehouse` if it already exists.
2. Run `scripts/tables_creation` and `scripts/silver_tables.sql` to create the tables.
3. Change the file paths in `scripts/load_bronze.sql` to your own folder, then run it.
4. Run `scripts/load_silver.sql` and `scripts/gold_views.sql`.
5. Load the data:

```sql
EXEC bronze.load_bronze;
EXEC silver.load_silver;
```

The `tests` folder has a script to check each layer. In the bronze one the expected and actual rows should match. The silver and gold queries should return no rows.
