

/*
=============================================================
Bronze Layer - Table Creation Script
=============================================================

Script Purpose:
    This script creates the six Bronze Layer tables inside
    the datawarehouse database.

    The Bronze Layer stores raw data imported from CRM
    and ERP source systems without applying transformations.

Tables Created:
    CRM:
        1. bronze.crm_cust_info
        2. bronze.crm_prd_info
        3. bronze.crm_sales_details

    ERP:
        4. bronze.erp_cust_az12
        5. bronze.erp_loc_a101
        6. bronze.erp_px_cat_g1v2

Important Notes:
    - Existing tables are dropped before recreation.
    - Column names and data types follow the source CSV files.
    - No data cleaning or transformation is performed here.
    - In this project, names such as `bronze.crm_cust_info`
      are literal table names inside the datawarehouse database.
    - MySQL uses backticks to quote these table names.

=============================================================
*/


-- ===========================================================
-- 1. Create and Select Database
-- ===========================================================

CREATE DATABASE IF NOT EXISTS datawarehouse;

USE datawarehouse;


-- ===========================================================
-- 2. CRM Tables
-- ===========================================================

-- -----------------------------------------------------------
-- Table: bronze.crm_cust_info
-- Purpose: Stores raw customer master information.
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
-- Table: bronze.crm_prd_info
-- Purpose: Stores raw product master information.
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
-- Table: bronze.crm_sales_details
-- Purpose: Stores raw sales transaction information.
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
-- 3. ERP Tables
-- ===========================================================

-- -----------------------------------------------------------
-- Table: bronze.erp_cust_az12
-- Purpose: Stores additional customer information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.erp_cust_az12`;

CREATE TABLE `bronze.erp_cust_az12` (
    cid VARCHAR(50),
    bdate DATE,
    gen VARCHAR(50)
);


-- -----------------------------------------------------------
-- Table: bronze.erp_loc_a101
-- Purpose: Stores customer location information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.erp_loc_a101`;

CREATE TABLE `bronze.erp_loc_a101` (
    cid VARCHAR(50),
    cntry VARCHAR(50)
);


-- -----------------------------------------------------------
-- Table: bronze.erp_px_cat_g1v2
-- Purpose: Stores product category information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `bronze.erp_px_cat_g1v2`;

CREATE TABLE `bronze.erp_px_cat_g1v2` (
    id VARCHAR(50),
    cat VARCHAR(50),
    subcat VARCHAR(50),
    maintenance VARCHAR(50)
);


-- ===========================================================
-- 4. Bronze Table Creation Completed
-- ===========================================================

-- The six Bronze tables have now been created.
-- CSV data loading is handled separately.
-- Data validation will be performed in a separate script.
