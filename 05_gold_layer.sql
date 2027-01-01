-- Purpose: Integrate CRM customer details with ERP location and demographic
-- information to create a consolidated customer dimension.

CREATE OR REPLACE VIEW `gold.dim_customers` AS
SELECT distinct
ROW_NUMBER() OVER (ORDER BY ci.cst_id) AS customer_key,
ci.cst_id                              AS customer_id,
ci.cst_key                             AS customer_num,
ci.cst_firstname                       AS first_name,
ci.cst_lastname                        AS last_name,
ci.cst_material_status                 AS material_status,
ci.cst_gender                          AS gender,
la.cntry                               AS country,
ca.bdate                               AS bdate,
CAST(ci.dwh_create_date AS DATE)       AS create_date
FROM `silver.crm_cust_info` AS ci
LEFT JOIN `silver.erp_loc_a101` AS la
ON ci.cst_key = la.cid
LEFT JOIN `silver.erp_cust_az12` AS ca
ON ca.cid = ci.cst_key
WHERE ci.cst_id != 0;

-- =============================================================================
-- 2. CUSTOMER DIMENSION - DATA QUALITY CHECKS
-- =============================================================================

-- Review available customer gender values.
SELECT DISTINCT gender
FROM `gold.dim_customers`;

-- Identify duplicate customer business IDs.
SELECT
customer_id,
COUNT(*) AS total_count
FROM `gold.dim_customers`
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Identify CRM customer keys without a matching ERP location record.
SELECT ci.cst_key
FROM `silver.crm_cust_info` AS ci
WHERE NOT EXISTS (
SELECT 1
FROM `silver.erp_loc_a101` AS la
WHERE la.cid = ci.cst_key
);

-- Identify duplicate customer IDs in the ERP demographic table.
SELECT
cid,
COUNT(*) AS total_count
FROM `silver.erp_cust_az12`
GROUP BY cid
HAVING COUNT(*) > 1;

-- =============================================================================
-- 3. PRODUCT DIMENSION
-- =============================================================================
-- Purpose: Integrate CRM product details with ERP category information,
-- retaining active products and one selected record per product business key.

CREATE OR REPLACE VIEW `gold.dim_products` AS
SELECT
ROW_NUMBER() OVER (ORDER BY prd_key) AS product_key,
product_id,
product_num,
product_name,
category_id,
cat,
subcat,
maintenance,
product_cost,
product_line,
start_date
FROM (
SELECT
ROW_NUMBER() OVER (
PARTITION BY pi.prd_key
ORDER BY pi.prd_start_dt DESC, pi.prd_id DESC
) AS rn,
pi.prd_key      AS prd_key,
pi.prd_id       AS product_id,
pi.prd_key      AS product_num,
pi.prd_nm       AS product_name,
pi.cat_id       AS category_id,
pc.cat          AS cat,
pc.subcat       AS subcat,
pc.maintenance  AS maintenance,
pi.prd_cost     AS product_cost,
pi.prd_line     AS product_line,
pi.prd_start_dt AS start_date
FROM `silver.crm_prd_info` AS pi
LEFT JOIN `silver.erp_px_cat_g1v2` AS pc
ON pc.id = pi.cat_id
WHERE pi.prd_end_dt IS NULL
) AS t
WHERE rn = 1;

-- =============================================================================
-- 4. PRODUCT DIMENSION - DATA QUALITY CHECKS
-- =============================================================================

-- Review product dimension records.
SELECT *
FROM `gold.dim_products`;

-- Identify duplicate product business keys.
SELECT
product_num,
COUNT(*) AS total_count
FROM `gold.dim_products`
GROUP BY product_num
HAVING COUNT(*) > 1;

-- Identify duplicate product IDs.
SELECT
product_id,
COUNT(*) AS total_count
FROM `gold.dim_products`
GROUP BY product_id
HAVING COUNT(*) > 1;

-- =============================================================================
-- 5. SALES FACT
-- =============================================================================
-- Purpose: Integrate sales transactions with customer and product surrogate
-- keys to create a consolidated sales fact view.

CREATE OR REPLACE VIEW `gold.facts_sales` AS
SELECT
dc.customer_key    AS customer_key,
dp.product_key     AS product_key,
sd.sls_ord_num     AS order_num,
sd.sls_prd_key     AS product_num,
sd.sls_cust_id     AS customer_id,
sd.sls_order_dt    AS order_date,
sd.sls_ship_dt     AS ship_date,
sd.sls_due_dt      AS due_date,
sd.slss_sales      AS sales,
sd.sls_quantity    AS quantity,
sd.sls_price       AS price,
sd.dwh_create_date AS create_date
FROM `silver.crm_sales_details` AS sd
LEFT JOIN `gold.dim_customers` AS dc
ON dc.customer_id = sd.sls_cust_id
LEFT JOIN `gold.dim_products` AS dp
ON dp.product_num = sd.sls_prd_key;

-- =============================================================================
-- 6. SALES FACT - DATA QUALITY CHECKS
-- =============================================================================

-- Review sales fact records.
SELECT *
FROM `gold.facts_sales`;

-- Calculate total sales.
SELECT
SUM(sales) AS total_sales
FROM `gold.facts_sales`;

-- Identify sales records without a matching customer dimension key.
SELECT COUNT(*) AS unmatched_customers
FROM `gold.facts_sales`
WHERE customer_key IS NULL;

-- Identify sales records without a matching product dimension key.
SELECT COUNT(*) AS unmatched_products
FROM `gold.facts_sales`
WHERE product_key IS NULL;

-- =============================================================================
-- 7. GOLD LAYER - FINAL VALIDATION
-- =============================================================================
