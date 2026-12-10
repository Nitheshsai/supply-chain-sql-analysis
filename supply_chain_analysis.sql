-- =====================================================================
-- Supply Chain & Inventory Analysis (MySQL 8)
-- Dataset: Kaggle "Supply Chain Analysis" (supply_chain_data.csv, 100 rows)
-- Goal: evaluate supplier performance, product quality, stock-out risk
--       and logistics costs
--
-- Before running: import supply_chain_data.csv into a new table named
-- `supply_chain_raw` using MySQL Workbench's Table Data Import Wizard.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS supply_chain;
USE supply_chain;
DROP TABLE IF EXISTS products_clean;

CREATE TABLE products_clean AS
SELECT
    `SKU`                                        AS sku,
    `Product type`                               AS product_type,
    CAST(`Price` AS DECIMAL(10,2))               AS price,
    `Availability`                               AS availability,
    `Number of products sold`                    AS units_sold,
    CAST(`Revenue generated` AS DECIMAL(12,2))   AS revenue,
    `Customer demographics`                      AS customer_demographics,
    `Stock levels`                               AS stock_level,
    `Lead times`                                 AS customer_lead_time_days,
    `Order quantities`                           AS order_quantity,
    `Shipping times`                             AS shipping_time_days,
    `Shipping carriers`                          AS shipping_carrier,
    CAST(`Shipping costs` AS DECIMAL(10,2))      AS shipping_cost,
    `Supplier name`                              AS supplier_name,
    `Location`                                   AS location,
    `Lead time`                                  AS supplier_lead_time_days,
    `Production volumes`                         AS production_volume,
    `Manufacturing lead time`                    AS mfg_lead_time_days,
    CAST(`Manufacturing costs` AS DECIMAL(10,2)) AS mfg_cost,
    `Inspection results`                         AS inspection_result,
    CAST(`Defect rates` AS DECIMAL(6,3))         AS defect_rate_pct,
    `Transportation modes`                       AS transport_mode,
    `Routes`                                     AS route,
    CAST(`Costs` AS DECIMAL(10,2))               AS logistics_cost
FROM supply_chain_raw;

-- Checks: should return 100 rows, then show a preview
SELECT COUNT(*) AS total_rows FROM products_clean;
SELECT * FROM products_clean LIMIT 5;

-- DQ1. Duplicate SKU check
SELECT
    sku,
    COUNT(*) AS duplicate_count
FROM products_clean
GROUP BY sku
HAVING COUNT(*) > 1;

-- DQ2. Missing values assessment
SELECT
    SUM(sku IS NULL) AS missing_sku,
    SUM(product_type IS NULL) AS missing_product_type,
    SUM(price IS NULL) AS missing_price,
    SUM(availability IS NULL) AS missing_availability,
    SUM(units_sold IS NULL) AS missing_units_sold,
    SUM(revenue IS NULL) AS missing_revenue,
    SUM(stock_level IS NULL) AS missing_stock_level,
    SUM(order_quantity IS NULL) AS missing_order_quantity,
    SUM(shipping_time_days IS NULL) AS missing_shipping_time,
    SUM(shipping_cost IS NULL) AS missing_shipping_cost,
    SUM(supplier_name IS NULL) AS missing_supplier,
    SUM(location IS NULL) AS missing_location,
    SUM(supplier_lead_time_days IS NULL) AS missing_supplier_lead_time,
    SUM(mfg_cost IS NULL) AS missing_mfg_cost,
    SUM(inspection_result IS NULL) AS missing_inspection,
    SUM(defect_rate_pct IS NULL) AS missing_defect_rate,
    SUM(transport_mode IS NULL) AS missing_transport_mode,
    SUM(route IS NULL) AS missing_route,
    SUM(logistics_cost IS NULL) AS missing_logistics_cost
FROM products_clean;

-- DQ3. Invalid numerical values assessment
SELECT *
FROM products_clean
WHERE price < 0
   OR revenue < 0
   OR units_sold < 0
   OR stock_level < 0
   OR order_quantity < 0
   OR shipping_time_days < 0
   OR shipping_cost < 0
   OR supplier_lead_time_days < 0
   OR mfg_cost < 0
   OR defect_rate_pct < 0
   OR defect_rate_pct > 100
   OR logistics_cost < 0;

-- DQ4. Inspection result validation
SELECT
    inspection_result,
    COUNT(*) AS total_records
FROM products_clean
GROUP BY inspection_result;

-- Q1. Headline KPIs
SELECT
    COUNT(*)                         AS total_skus,
	COUNT(DISTINCT sku) AS unique_skus,
    SUM(revenue)                     AS total_revenue,
    SUM(units_sold)                  AS total_units_sold,
    ROUND(AVG(defect_rate_pct), 2)   AS avg_defect_rate_pct,
    SUM(logistics_cost)              AS total_logistics_cost
FROM products_clean;

-- Q2. Revenue by product type with % share
SELECT
    product_type,
    COUNT(*)      AS skus,
    SUM(revenue)  AS revenue,
    ROUND(SUM(revenue) * 100 / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM products_clean
GROUP BY product_type
ORDER BY revenue DESC;

-- Q3. Supplier scorecard (ranked by quality: lowest defect rate = rank 1)
SELECT
    supplier_name,
    COUNT(*) AS records_supplied,
    SUM(revenue) AS revenue,

    ROUND(AVG(supplier_lead_time_days), 1)
        AS avg_lead_time_days,

    ROUND(AVG(mfg_cost), 2)
        AS avg_mfg_cost,

    ROUND(AVG(defect_rate_pct), 2)
        AS avg_defect_rate_pct,

    SUM(CASE
        WHEN inspection_result = 'Pass' THEN 1
        ELSE 0
    END) AS pass_count,

    SUM(CASE
        WHEN inspection_result = 'Fail' THEN 1
        ELSE 0
    END) AS fail_count,

    SUM(CASE
        WHEN inspection_result = 'Pending' THEN 1
        ELSE 0
    END) AS pending_count,

    ROUND(
        SUM(CASE
            WHEN inspection_result = 'Fail' THEN 1
            ELSE 0
        END) * 100.0 /
        NULLIF(SUM(CASE
            WHEN inspection_result IN ('Pass', 'Fail') THEN 1
            ELSE 0
        END), 0),
        2
    ) AS completed_inspection_fail_pct,

    RANK() OVER (
        ORDER BY AVG(defect_rate_pct)
    ) AS quality_rank

FROM products_clean
GROUP BY supplier_name
ORDER BY quality_rank;

-- Q4. Inspection results per supplier (pivot)
SELECT
    supplier_name,
    SUM(CASE WHEN inspection_result = 'Pass'    THEN 1 ELSE 0 END) AS pass_count,
    SUM(CASE WHEN inspection_result = 'Fail'    THEN 1 ELSE 0 END) AS fail_count,
    SUM(CASE WHEN inspection_result = 'Pending' THEN 1 ELSE 0 END) AS pending_count
FROM products_clean
GROUP BY supplier_name
ORDER BY fail_count DESC;

-- Q5. Stock-out risk: SKUs where stock on hand is below the order quantity
SELECT
    sku,
    product_type,
    supplier_name,
    stock_level,
    order_quantity,
    order_quantity - stock_level AS shortfall,
    supplier_lead_time_days
FROM products_clean
WHERE stock_level < order_quantity
ORDER BY shortfall DESC;

-- Q6. Product Sales and Inventory Analysis
SELECT
    product_type,

    COUNT(*) AS product_records,

    SUM(units_sold) AS total_units_sold,

    SUM(stock_level) AS total_stock_available,

    SUM(order_quantity) AS total_order_quantity,

    ROUND(
        SUM(stock_level) * 100.0 /
        NULLIF(SUM(order_quantity), 0),
        2
    ) AS inventory_coverage_pct

FROM products_clean

GROUP BY product_type

ORDER BY inventory_coverage_pct;

-- Q7. Shipping carrier comparison
SELECT
    shipping_carrier,
    COUNT(*)                          AS product_records,
    ROUND(AVG(shipping_time_days), 1) AS avg_shipping_days,
    ROUND(AVG(shipping_cost), 2)      AS avg_shipping_cost
FROM products_clean
GROUP BY shipping_carrier
ORDER BY avg_shipping_cost;

-- Q8. Logistics cost by transport mode and route
SELECT
    transport_mode,
    route,
    COUNT(*)                     AS product_records,
    ROUND(AVG(logistics_cost), 2) AS avg_logistics_cost
FROM products_clean
GROUP BY transport_mode, route
ORDER BY avg_logistics_cost DESC;

-- Q9. Performance by city
SELECT
    location,
    COUNT(*)                        AS skus,
    SUM(revenue)                    AS revenue,
    ROUND(AVG(mfg_cost), 2)         AS avg_mfg_cost,
    ROUND(AVG(defect_rate_pct), 2)  AS avg_defect_rate_pct
FROM products_clean
GROUP BY location
ORDER BY revenue DESC;

-- Q10. Top 3 SKUs by revenue within each product type
WITH ranked AS (
    SELECT
        product_type,
        sku,
        revenue,
        RANK() OVER (PARTITION BY product_type ORDER BY revenue DESC) AS rnk
    FROM products_clean
)
SELECT product_type, sku, revenue, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY product_type, rnk;

-- Q11. Quality risk: SKUs with defect rate above the overall average
SELECT
    sku,
    product_type,
    supplier_name,
    defect_rate_pct,
    inspection_result
FROM products_clean
WHERE defect_rate_pct > (SELECT AVG(defect_rate_pct) FROM products_clean)
ORDER BY defect_rate_pct DESC;

-- Q12. Priority restock list: top-3 revenue SKUs per category that are at stock-out risk
WITH top_skus AS (
    SELECT
        sku,
        product_type,
        revenue,
        stock_level,
        order_quantity,
        supplier_name,
        supplier_lead_time_days,

        RANK() OVER (
            PARTITION BY product_type
            ORDER BY revenue DESC
        ) AS revenue_rank

    FROM products_clean
)

SELECT
    product_type,
    sku,
    revenue,
    revenue_rank,
    stock_level,
    order_quantity,
    order_quantity - stock_level AS shortfall,
    supplier_name,
    supplier_lead_time_days

FROM top_skus

WHERE revenue_rank <= 3
  AND stock_level < order_quantity

ORDER BY revenue DESC;