# Architecture & Modeling Notes (`gdb0041`)

## 1. Three-Tier Fiscal Year Optimization
To support September–August fiscal reporting across different query patterns:
1. **`dim_date` Table**: Joins on `calendar_date = date` when calendar attributes are needed.
2. **User-Defined Functions (`get_fiscal_year`, `get_fiscal_quarter`)**: Reusable encapsulation for ad-hoc filters.
3. **Generated Columns (`fiscal_year`)**: Added directly to `fact_sales_monthly`, `fact_act_est`, and `dim_date` using `YEAR((date + INTERVAL 4 MONTH))` so queries avoid row-by-row UDF invocation overhead.

## 2. Consolidated Actuals & Estimates (`fact_act_est`)
`fact_act_est` merges `fact_sales_monthly` (`sold_quantity`) and `fact_forecast_monthly` (`forecast_quantity`) at the `(date, product_code, customer_code)` grain. This simplifies forecast accuracy calculations (`net_err`, `abs_err`, `forecast_accuracy`) inside `get_forecast_accuracy`.

## 3. Technical Notes & Potential Improvements
- **Pre-Invoice Discount Rounding in `sales_postinv_discount`**:
  - The current view uses `ROUND((1 - s.pre_invoice_discount_pct), 0) * s.gross_price_total`. Rounding `(1 - pre_invoice_discount_pct)` to `0` decimal places rounds fractional multipliers (e.g., `0.85`) to `1`. Removing `ROUND(..., 0)` or rounding to `4` decimal places will preserve exact discount percentages if higher precision is desired.
- **Division Grouping in `get_top_n_products_per_division_by_wty_sold`**:
  - `cte1` selects `p.division, p.product` while grouping by `p.product`. Grouping by `p.division, p.product` ensures full compliance with `ONLY_FULL_GROUP_BY` SQL mode.
- **Null Regions in Regional Share Analysis**:
  - `market_share_per_region.csv` includes 18 customer rows where `dim_customer.region` is `NULL`, which `PARTITION BY region` groups into its own partition.
