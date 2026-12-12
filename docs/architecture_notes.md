# Architecture & Data Modeling Notes

## Database Overview

The project uses the `gdb0041` schema and separates descriptive attributes from transactional measures.

- **Dimension layer:** `dim_customer`, `dim_date`, and `dim_product`.
- **Fact layer:** monthly sales, forecasts, actual-versus-estimate data, gross prices, manufacturing costs, and invoice deduction and freight measures.

## Fiscal Calendar

The reporting year runs from September through August. The fiscal year is derived by adding four months to the calendar date before extracting the year:

`YEAR(DATE_ADD(date, INTERVAL 4 MONTH))`

The fiscal quarters are September–November (Q1), December–February (Q2), March–May (Q3), and June–August (Q4).

## Actuals and Forecasts

`fact_act_est` brings actual sold quantities and forecast quantities together at the `(date, product_code, customer_code)` grain. This structure supports customer-level forecast analysis through the `get_forecast_accuracy` procedure.

## Gross-to-Net Reporting

The sales reporting views form a staged calculation:

1. `gross_sales` combines actual quantities with fiscal-year gross prices.
2. `sales_preinv_discount` associates pre-invoice discount rates with sales.
3. `sales_postinv_discount` calculates net invoice sales and incorporates post-invoice deductions.
4. `net_sales` applies post-invoice deductions to expose net sales for analysis.

The pre-invoice calculation applies the fractional discount multiplier to gross sales and rounds the resulting monetary value to two decimal places.

## Product Ranking by Division

The `get_top_n_products_per_division_by_qty_sold` procedure aggregates sold quantity at the division-and-product level. A `DENSE_RANK()` window function partitions the results by division and orders products by total quantity sold in descending order. This produces an independent ranking for each division and preserves ties.

## SQL Design Techniques

- Generated fiscal-year columns support consistent fiscal filtering.
- User-defined functions centralize fiscal-year and fiscal-quarter logic.
- Views organize the gross-to-net calculation into reusable stages.
- Common table expressions make analytical transformations easier to follow.
- Window functions support ranking and share calculations.
