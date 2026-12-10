# Supply Chain & Inventory Analysis (MySQL)

## Overview
Analysed supply chain data for a fashion & beauty company (100 SKUs across
haircare, skincare and cosmetics) to evaluate supplier performance, product
quality, inventory coverage, stock-out risk and logistics costs.

## Dataset
[Supply Chain Analysis – Kaggle](https://www.kaggle.com/datasets/harshsingh2209/supply-chain-analysis)
– 100 rows, 24 columns covering sales, inventory, suppliers, manufacturing,
inspection results and shipping.

## Tools & Skills
MySQL 8 · Data cleaning (renaming, type casting) · Data quality checks ·
Aggregations · CASE pivots · NULLIF for safe division · Subqueries · CTEs ·
Window functions (RANK, SUM OVER)

## Data Quality Checks
Before analysis, the cleaned data was validated:
- **DQ1 – Duplicates:** no duplicate SKUs found
- **DQ2 – Missing values:** no NULLs in any analysed column
- **DQ3 – Invalid values:** no negative prices, costs, quantities or out-of-range defect rates
- **DQ4 – Inspection categories:** only 3 valid values (Pass 23, Fail 36, Pending 41)

## Business Questions
1. What are the headline KPIs (revenue, units, defect rate, logistics cost)?
2. Which product categories drive revenue?
3. Which suppliers perform best on quality, cost and lead time?
4. How do inspection outcomes vary by supplier?
5. Which SKUs are at risk of stock-out?
6. Does current stock cover order demand in each category?
7. How do shipping carriers compare on cost and speed?
8. Which transport modes and routes are most expensive?
9. How do cities compare on revenue, cost and quality?
10. What are the top 3 SKUs by revenue in each category?
11. Which SKUs have above-average defect rates?
12. Which high-revenue SKUs need priority restocking?

## Key Findings
1. **Supplier 1 is the most reliable supplier** – lowest defect rate (1.80%), shortest lead
   time (14.8 days), and the highest revenue across 27 SKUs.
2. **Supplier 4 is a quality risk** – all 12 of its completed inspections failed (100% fail
   rate) and none passed, despite the highest average manufacturing cost (62.71).
3. **41% of SKUs are still pending inspection**, leaving quality status unknown for
   a large share of products.
4. **Skincare is under-stocked** – the largest revenue category (41.8%) has stock covering
   only 76.6% of order quantity, while haircare (111%) and cosmetics (114%) are fully covered.
5. **54 of 100 SKUs have stock below order quantity**, including 6 of the top 9
   revenue-generating SKUs (e.g. SKU2: 1 unit in stock vs 88 ordered).
6. **Cosmetics has the highest revenue per SKU**, even though skincare leads total
   revenue because it has the most SKUs.
7. **Route B is the costliest route across all transport modes**; Sea freight on
   Routes A and C is the cheapest option.
8. **Shipping carriers differ very little in cost** (5.51–5.60); Carrier B is slightly faster.

## Sample Results

**Supplier scorecard (Q3)**
![Supplier scorecard](screenshots/q3_supplier_scorecard.png)

**Inspection results by supplier (Q4)**
![Inspection results](screenshots/q4_inspection_by_supplier.png)

**Inventory coverage by category (Q6)**
![Inventory coverage](screenshots/q6_inventory_coverage.png)

**Priority restock list (Q12)**
![Priority restock list](screenshots/q12_priority_restock.png)

## Recommendations
- Prioritise restocking the 6 high-revenue SKUs at stock-out risk (Q12) – starting with
  SKU2 (largest shortfall) and SKU31 (24-day supplier lead time).
- Increase skincare replenishment to bring stock coverage above 100% of order quantity.
- Review or replace Supplier 4, and shift volume toward Supplier 1 where possible.
- Clear the inspection backlog before pending products reach customers.
- Move non-urgent shipments off Route B and onto Sea freight where timelines allow.

## Data Limitations
- The dataset is synthetic: revenue does not always equal price × units sold
  (e.g. SKU2), so the `revenue` column was used as given.
- Only 100 SKUs; some route/mode groups have just 3–5 shipments, so those
  comparisons are indicative, not conclusive.

## Files
- `supply_chain_analysis.sql` – cleaning, 4 data quality checks and 12 analysis queries
- `data/supply_chain_data.csv` – original dataset
- `screenshots/` – query results
