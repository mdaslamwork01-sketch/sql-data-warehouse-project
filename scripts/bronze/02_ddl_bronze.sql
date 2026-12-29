
/*
=============================================================
Project: SQL Data Warehouse
Layer: Bronze
Script: 02_bronze_layer.sql
Database: datawarehouse
=============================================================

PURPOSE:
    This script creates and loads the Bronze Layer of the
    data warehouse using raw CRM and ERP CSV files.

OPERATIONS:
    1. Configure local file loading.
    2. Create six Bronze tables.
    3. Load raw CSV data into the tables.
    4. Validate the imported data using row counts.

LOADING STRATEGY:
    Full Load (Drop, Create, and Import).

IMPORTANT:
    - Raw data is stored without business transformations.
    - Existing Bronze tables are dropped and recreated.
    - CSV file paths must be updated if the project is moved
      to another computer.
    - LOCAL INFILE must be enabled on the server and client.

=============================================================
*/


-- ===========================================================
-- 1. DATABASE CONFIGURATION
-- ===========================================================

CREATE DATABASE IF NOT EXISTS datawarehouse;

USE datawarehouse;

-- Check local file loading configuration.
SHOW GLOBAL VARIABLES LIKE 'local_infile';

-- Enable local file loading.
SET GLOBAL local_infile = 1;


-- ===========================================================
-- 2. CREATE CRM TABLES
-- ===========================================================


-- -----------------------------------------------------------
-- 2.1 Table: bronze.crm_cust_info
-- Purpose: Customer master information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.crm_cust_info`;

CREATE TABLE `bronze.crm_cust_info` (
    cst_id INT PRIMARY KEY,
    cst_key VARCHAR(50),
    cst_firstname VARCHAR(50),
    cst_lastname VARCHAR(50),
    cst_material_status VARCHAR(50),
    cst_gender VARCHAR(50),
    cst_create_date DATE
);


-- -----------------------------------------------------------
-- 2.2 Table: bronze.crm_prd_info
-- Purpose: Product master information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.crm_prd_info`;

CREATE TABLE `bronze.crm_prd_info` (
    prd_id INT PRIMARY KEY,
    prd_key VARCHAR(50),
    prd_nm VARCHAR(100),
    prd_cost INT,
    prd_line VARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt DATE
);


-- -----------------------------------------------------------
-- 2.3 Table: bronze.crm_sales_details
-- Purpose: Sales transaction information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.crm_sales_details`;

CREATE TABLE `bronze.crm_sales_details` (
    sls_ord_num VARCHAR(50),
    sls_prd_key VARCHAR(50),
    sls_cust_id INT,
    sls_order_dt INT,
    sls_ship_dt INT,
    sls_due_dt INT,
    slss_sales INT,
    sls_quantity INT,
    sls_price INT
);


-- ===========================================================
-- 3. CREATE ERP TABLES
-- ===========================================================


-- -----------------------------------------------------------
-- 3.1 Table: bronze.erp_cust_az12
-- Purpose: Additional customer information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.erp_cust_az12`;

CREATE TABLE `bronze.erp_cust_az12` (
    cid VARCHAR(50),
    bdate DATE,
    gen VARCHAR(50)
);


-- -----------------------------------------------------------
-- 3.2 Table: bronze.erp_loc_a101
-- Purpose: Customer location information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.erp_loc_a101`;

CREATE TABLE `bronze.erp_loc_a101` (
    cid VARCHAR(50),
    cntry VARCHAR(50)
);


-- -----------------------------------------------------------
-- 3.3 Table: bronze.erp_px_cat_g1v2
-- Purpose: Product category information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.erp_px_cat_g1v2`;

CREATE TABLE `bronze.erp_px_cat_g1v2` (
    id VARCHAR(50),
    cat VARCHAR(50),
    subcat VARCHAR(50),
    maintenance VARCHAR(50)
);


-- ===========================================================
-- 4. LOAD CRM DATA
-- ===========================================================


-- -----------------------------------------------------------
-- 4.1 Load CRM Customer Data
-- Source: cust_info.csv
-- -----------------------------------------------------------

LOAD DATA LOCAL INFILE
'C:/Apps/Data with baraa/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/cust_info.csv'
INTO TABLE `bronze.crm_cust_info`
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- -----------------------------------------------------------
-- 4.2 Load CRM Product Data
-- Source: prd_info.csv
-- -----------------------------------------------------------

LOAD DATA LOCAL INFILE
'C:/Apps/Data with baraa/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/prd_info.csv'
INTO TABLE `bronze.crm_prd_info`
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- -----------------------------------------------------------
-- 4.3 Load CRM Sales Data
-- Source: sales_details.csv
-- -----------------------------------------------------------

LOAD DATA LOCAL INFILE
'C:/Apps/Data with baraa/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/sales_details.csv'
INTO TABLE `bronze.crm_sales_details`
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- ===========================================================
-- 5. LOAD ERP DATA
-- ===========================================================


-- -----------------------------------------------------------
-- 5.1 Load ERP Customer Data
-- Source: CUST_AZ12.csv
-- -----------------------------------------------------------

LOAD DATA LOCAL INFILE
'C:/Apps/Data with baraa/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/CUST_AZ12.csv'
INTO TABLE `bronze.erp_cust_az12`
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- -----------------------------------------------------------
-- 5.2 Load ERP Location Data
-- Source: LOC_A101.csv
-- -----------------------------------------------------------

LOAD DATA LOCAL INFILE
'C:/Apps/Data with baraa/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/LOC_A101.csv'
INTO TABLE `bronze.erp_loc_a101`
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- -----------------------------------------------------------
-- 5.3 Load ERP Product Category Data
-- Source: PX_CAT_G1V2.csv
-- -----------------------------------------------------------

LOAD DATA LOCAL INFILE
'C:/Apps/Data with baraa/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/PX_CAT_G1V2.csv'
INTO TABLE `bronze.erp_px_cat_g1v2`
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- ===========================================================
-- 6. DATA VALIDATION
-- ===========================================================

-- Check the number of records imported into each table.

SELECT 'crm_cust_info' AS table_name,
       COUNT(*) AS total_rows
FROM `bronze.crm_cust_info`

UNION ALL

SELECT 'crm_prd_info', COUNT(*)
FROM `bronze.crm_prd_info`

UNION ALL

SELECT 'crm_sales_details', COUNT(*)
FROM `bronze.crm_sales_details`

UNION ALL

SELECT 'erp_cust_az12', COUNT(*)
FROM `bronze.erp_cust_az12`

UNION ALL

SELECT 'erp_loc_a101', COUNT(*)
FROM `bronze.erp_loc_a101`

UNION ALL

SELECT 'erp_px_cat_g1v2', COUNT(*)
FROM `bronze.erp_px_cat_g1v2`;


-- ===========================================================
-- END OF BRONZE LAYER SCRIPT
-- ===========================================================

