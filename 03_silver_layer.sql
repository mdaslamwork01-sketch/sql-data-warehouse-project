

/*
=============================================================
Project: SQL Data Warehouse
Layer: Silver
Script: 03_silver_layer.sql
Database: datawarehouse
=============================================================

SCRIPT PURPOSE:

    This script creates and loads the six Silver Layer tables
    inside the datawarehouse database.

    The Silver Layer performs data cleansing, standardization,
    validation and transformation of raw data received from
    the Bronze Layer.

PURPOSE:

    Transform raw CRM and ERP data into clean, standardized
    and structured datasets ready for the Gold Layer.

TABLES CREATED:

    CRM:
        1. silver.crm_cust_info
        2. silver.crm_prd_info
        3. silver.crm_sales_details

    ERP:
        4. silver.erp_cust_az12
        5. silver.erp_loc_a101
        6. silver.erp_px_cat_g1v2

OPERATIONS:

    1. Create six Silver Layer tables.
    2. Clean and standardize CRM customer information.
    3. Remove duplicate customer records.
    4. Standardize product keys and product line values.
    5. Calculate product validity end dates.
    6. Convert and validate sales transaction dates.
    7. Standardize sales, quantity and price values.
    8. Clean ERP customer information.
    9. Standardize ERP country names.
    10. Clean ERP product category information.
    11. Maintain warehouse processing timestamps.
    12. Validate transformed records.

TRANSFORMATION STRATEGY:

    Source: Bronze Layer
    Target: Silver Layer

    Data is extracted from Bronze tables, transformed using
    SQL cleansing and business rules, and loaded into the
    corresponding Silver tables.

LOADING STRATEGY:

    Initial Load using INSERT INTO ... SELECT.

    Incremental loading and automation are handled separately
    through the sp_load_silver stored procedure.

IMPORTANT NOTES:

    - Bronze tables remain unchanged.
    - Data cleansing is performed in the Silver Layer.
    - Duplicate customer IDs are handled using ROW_NUMBER().
    - Invalid zero dates are converted to NULL.
    - Product category IDs are derived from product keys.
    - Product validity dates are calculated using LEAD().
    - Invalid sales dates are converted to NULL.
    - NULLIF() is used to prevent division-by-zero errors.
    - Future birth dates are converted to NULL.
    - Country codes are standardized into country names.
    - Unmatched ERP category IDs are retained for investigation.
    - CURRENT_TIMESTAMP() maintains warehouse processing time.
    - This initial-load script should not be rerun against
      populated Silver tables without handling existing records.

=============================================================
*/


-- ===========================================================
-- 1. DATABASE CONFIGURATION
-- ===========================================================

CREATE DATABASE IF NOT EXISTS `datawarehouse`;

USE `datawarehouse`;


-- ===========================================================
-- 2. CREATE CRM TABLES
-- ===========================================================


-- -----------------------------------------------------------
-- 2.1 Table: silver.crm_cust_info
-- Purpose: Customer master information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `silver.crm_cust_info`;

CREATE TABLE `silver.crm_cust_info` (
    cst_id INT PRIMARY KEY,
    cst_key VARCHAR(50),
    cst_firstname VARCHAR(50),
    cst_lastname VARCHAR(50),
    cst_material_status VARCHAR(50),
    cst_gender VARCHAR(50),
    cst_create_date DATE,

    dwh_create_date DATETIME(6)
        DEFAULT CURRENT_TIMESTAMP(6)
);


-- -----------------------------------------------------------
-- 2.2 Table: silver.crm_prd_info
-- Purpose: Product master information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `silver.crm_prd_info`;

CREATE TABLE `silver.crm_prd_info` (
    prd_id INT PRIMARY KEY,
    prd_key VARCHAR(50),
    cat_id VARCHAR(50),
    prd_nm VARCHAR(100),
    prd_cost INT,
    prd_line VARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt DATE,

    dwh_create_date DATETIME(6)
        DEFAULT CURRENT_TIMESTAMP(6)
);


-- -----------------------------------------------------------
-- 2.3 Table: silver.crm_sales_details
-- Purpose: Sales transaction information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `silver.crm_sales_details`;

CREATE TABLE `silver.crm_sales_details` (
    sls_ord_num VARCHAR(50),
    sls_prd_key VARCHAR(50),
    sls_cust_id INT,
    sls_order_dt DATE,
    sls_ship_dt DATE,
    sls_due_dt DATE,
    slss_sales INT,
    sls_quantity INT,
    sls_price INT,

    dwh_create_date DATETIME(6)
        DEFAULT CURRENT_TIMESTAMP(6)
);


-- ===========================================================
-- 3. CREATE ERP TABLES
-- ===========================================================


-- -----------------------------------------------------------
-- 3.1 Table: silver.erp_cust_az12
-- Purpose: Additional customer information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `silver.erp_cust_az12`;

CREATE TABLE `silver.erp_cust_az12` (
    cid VARCHAR(50),
    bdate DATE,
    gen VARCHAR(50),

    dwh_create_date DATETIME(6)
        DEFAULT CURRENT_TIMESTAMP(6)
);


-- -----------------------------------------------------------
-- 3.2 Table: silver.erp_loc_a101
-- Purpose: Customer location information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `silver.erp_loc_a101`;

CREATE TABLE `silver.erp_loc_a101` (
    cid VARCHAR(50),
    cntry VARCHAR(50),

    dwh_create_date DATETIME(6)
        DEFAULT CURRENT_TIMESTAMP(6)
);


-- -----------------------------------------------------------
-- 3.3 Table: silver.erp_px_cat_g1v2
-- Purpose: Product category information.
-- -----------------------------------------------------------

DROP TABLE IF EXISTS `silver.erp_px_cat_g1v2`;

CREATE TABLE `silver.erp_px_cat_g1v2` (
    id VARCHAR(50),
    cat VARCHAR(50),
    subcat VARCHAR(50),
    maintenance VARCHAR(50),

    dwh_create_date DATETIME(6)
        DEFAULT CURRENT_TIMESTAMP(6)
);


-- ===========================================================
-- 4. LOAD CRM DATA
-- ===========================================================


-- -----------------------------------------------------------
-- 4.1 Load CRM Customer Data
-- Source: bronze.crm_cust_info
-- Operations:
--   - Remove duplicate customer IDs.
--   - Trim customer names.
--   - Standardize marital status and gender.
--   - Convert invalid zero dates to NULL.
-- -----------------------------------------------------------

INSERT INTO `silver.crm_cust_info` (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_material_status,
    cst_gender,
    cst_create_date,
    dwh_create_date
)
SELECT
    t.cst_id,
    t.cst_key,
    TRIM(t.cst_firstname),
    TRIM(t.cst_lastname),

    CASE
        WHEN UPPER(TRIM(t.cst_material_status)) = 'M'
            THEN 'Married'
        WHEN UPPER(TRIM(t.cst_material_status)) = 'S'
            THEN 'Single'
        ELSE 'n/a'
    END,

    CASE
        WHEN UPPER(TRIM(t.cst_gender)) = 'M'
            THEN 'Male'
        WHEN UPPER(TRIM(t.cst_gender)) = 'F'
            THEN 'Female'
        ELSE 'n/a'
    END,

    STR_TO_DATE(
        NULLIF(t.create_date_text, '0000-00-00'),
        '%Y-%m-%d'
    ),

    CURRENT_TIMESTAMP()

FROM (
    SELECT
        b.cst_id,
        b.cst_key,
        b.cst_firstname,
        b.cst_lastname,
        b.cst_material_status,
        b.cst_gender,
        CAST(b.cst_create_date AS CHAR) AS create_date_text,

        ROW_NUMBER() OVER (
            PARTITION BY b.cst_id
            ORDER BY CAST(b.cst_create_date AS CHAR) DESC
        ) AS flag_last

    FROM `bronze.crm_cust_info` AS b
    WHERE b.cst_id IS NOT NULL

) AS t

WHERE t.flag_last = 1;


-- -----------------------------------------------------------
-- 4.2 Load CRM Product Data
-- Source: bronze.crm_prd_info
-- Operations:
--   - Extract product and category keys.
--   - Standardize product line values.
--   - Calculate product validity end dates.
-- -----------------------------------------------------------

INSERT INTO `silver.crm_prd_info` (
    prd_id,
    prd_key,
    cat_id,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt,
    dwh_create_date
)
SELECT
    b.prd_id,

    SUBSTRING(
        b.prd_key, 7, LENGTH(b.prd_key)
    ) AS prd_key,

    REPLACE(
        SUBSTRING(b.prd_key, 1, 5), '-', '_'
    ) AS cat_id,

    b.prd_nm,
    b.prd_cost,

    CASE
        WHEN TRIM(b.prd_line) = 'M' THEN 'Mountains'
        WHEN TRIM(b.prd_line) = 'S' THEN 'Other_Sales'
        WHEN TRIM(b.prd_line) = 'T' THEN 'Touring'
        WHEN TRIM(b.prd_line) = 'R' THEN 'Road'
        ELSE 'n/a'
    END AS prd_line,

    b.prd_start_dt,

    DATE_SUB(
        LEAD(b.prd_start_dt) OVER (
            PARTITION BY b.prd_key
            ORDER BY b.prd_start_dt
        ),
        INTERVAL 1 DAY
    ) AS prd_end_dt,

    CURRENT_TIMESTAMP()

FROM `bronze.crm_prd_info` AS b;


-- -----------------------------------------------------------
-- 4.3 Load CRM Sales Data
-- Source: bronze.crm_sales_details
-- Operations:
--   - Convert YYYYMMDD values into DATE.
--   - Convert invalid dates to NULL.
--   - Recalculate inconsistent sales values.
--   - Derive corrected quantity and price values.
-- -----------------------------------------------------------

INSERT INTO `silver.crm_sales_details` (
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt,
    slss_sales,
    sls_quantity,
    sls_price,
    dwh_create_date
)
SELECT
    s.sls_ord_num,
    s.sls_prd_key,
    s.sls_cust_id,

    CASE
        WHEN s.sls_order_dt <= 0
          OR LENGTH(s.sls_order_dt) <> 8 THEN NULL
        ELSE STR_TO_DATE(
            CAST(s.sls_order_dt AS CHAR), '%Y%m%d'
        )
    END,

    CASE
        WHEN s.sls_ship_dt <= 0
          OR LENGTH(s.sls_ship_dt) <> 8 THEN NULL
        ELSE STR_TO_DATE(
            CAST(s.sls_ship_dt AS CHAR), '%Y%m%d'
        )
    END,

    CASE
        WHEN s.sls_due_dt <= 0
          OR LENGTH(s.sls_due_dt) <> 8 THEN NULL
        ELSE STR_TO_DATE(
            CAST(s.sls_due_dt AS CHAR), '%Y%m%d'
        )
    END,

    s.clean_sales,
    s.clean_quantity,

    CASE
        WHEN s.sls_price IS NULL
          OR s.sls_price <= 0
          OR ABS(s.sls_price) <>
                s.clean_sales / NULLIF(s.clean_quantity, 0)
        THEN s.clean_sales / NULLIF(s.clean_quantity, 0)
        ELSE ABS(s.sls_price)
    END,

    CURRENT_TIMESTAMP()

FROM (
    SELECT
        q.*,

        CASE
            WHEN q.sls_quantity IS NULL
              OR q.sls_quantity <= 0
              OR q.sls_quantity <>
                    q.clean_sales / NULLIF(ABS(q.sls_price), 0)
            THEN q.clean_sales / NULLIF(ABS(q.sls_price), 0)
            ELSE q.sls_quantity
        END AS clean_quantity

    FROM (
        SELECT
            b.*,

            CASE
                WHEN b.slss_sales IS NULL
                  OR b.slss_sales <= 0
                  OR b.slss_sales <>
                        b.sls_quantity * ABS(b.sls_price)
                THEN b.sls_quantity * ABS(b.sls_price)
                ELSE b.slss_sales
            END AS clean_sales

        FROM `bronze.crm_sales_details` AS b

    ) AS q

) AS s;


-- ===========================================================
-- 5. LOAD ERP DATA
-- ===========================================================


-- -----------------------------------------------------------
-- 5.1 Load ERP Customer Data
-- Source: bronze.erp_cust_az12
-- Operations:
--   - Remove NAS prefix when present at the beginning.
--   - Convert future birth dates to NULL.
--   - Standardize gender values.
-- -----------------------------------------------------------

INSERT INTO `silver.erp_cust_az12` (
    cid,
    bdate,
    gen
)
SELECT
    CASE
        WHEN UPPER(TRIM(cid)) LIKE 'NAS%'
            THEN SUBSTRING(TRIM(cid), 4)
        ELSE TRIM(cid)
    END,

    CASE
        WHEN bdate > CURDATE() THEN NULL
        ELSE bdate
    END,

    CASE
        WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')
            THEN 'Male'
        WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE')
            THEN 'Female'
        ELSE 'n/a'
    END

FROM `bronze.erp_cust_az12`;


-- -----------------------------------------------------------
-- 5.2 Load ERP Location Data
-- Source: bronze.erp_loc_a101
-- Operations:
--   - Standardize country codes and country names.
--   - Handle NULL and blank country values.
-- -----------------------------------------------------------

INSERT INTO `silver.erp_loc_a101` (
    cid,
    cntry,
    dwh_create_date
)
SELECT
    cid,

    CASE
        WHEN cntry IS NULL OR TRIM(cntry) = ''
            THEN 'n/a'
        WHEN TRIM(cntry) = 'DE'
            THEN 'Germany'
        WHEN TRIM(cntry) IN ('US', 'United States')
            THEN 'USA'
        ELSE TRIM(cntry)
    END,

    CURRENT_TIMESTAMP()

FROM `bronze.erp_loc_a101`;


-- -----------------------------------------------------------
-- 5.3 Load ERP Product Category Data
-- Source: bronze.erp_px_cat_g1v2
-- Operations:
--   - Trim category and subcategory values.
--   - Preserve unmatched category IDs for investigation.
-- -----------------------------------------------------------

INSERT INTO `silver.erp_px_cat_g1v2` (
    id,
    cat,
    subcat,
    maintenance,
    dwh_create_date
)
SELECT
    TRIM(id),
    TRIM(cat),
    TRIM(subcat),
    TRIM(maintenance),
    CURRENT_TIMESTAMP()

FROM `bronze.erp_px_cat_g1v2`;


-- ===========================================================
-- 6. DATA VALIDATION
-- ===========================================================

-- Check the number of records loaded into each Silver table.

SELECT 'crm_cust_info' AS table_name,
       COUNT(*) AS total_rows
FROM `silver.crm_cust_info`

UNION ALL

SELECT 'crm_prd_info', COUNT(*)
FROM `silver.crm_prd_info`

UNION ALL

SELECT 'crm_sales_details', COUNT(*)
FROM `silver.crm_sales_details`

UNION ALL

SELECT 'erp_cust_az12', COUNT(*)
FROM `silver.erp_cust_az12`

UNION ALL

SELECT 'erp_loc_a101', COUNT(*)
FROM `silver.erp_loc_a101`

UNION ALL

SELECT 'erp_px_cat_g1v2', COUNT(*)
FROM `silver.erp_px_cat_g1v2`;


-- ===========================================================
-- END OF SILVER LAYER SCRIPT
-- ===========================================================
