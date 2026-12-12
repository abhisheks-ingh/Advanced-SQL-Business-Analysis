# GDB0041 Sales, Deductions & Forecast Analytics (MySQL)

An end-to-end SQL analytics and data warehousing project built on MySQL schema **`gdb0041`**. The project analyzes monthly sales, gross-to-net pricing deductions, forecast accuracy, top-N business rankings, and FY 2021 global and regional market share.

---

## Business Problem & Objectives

1. **Standardize Fiscal Reporting:** Align calendar dates to a **September–August fiscal year** using a date dimension, user-defined functions, and generated columns.
2. **Gross-to-Net Revenue Waterfall:** Build modular SQL views (`gross_sales` → `sales_preinv_discount` → `sales_postinv_discount` → `net_sales`) to calculate revenue after pre-invoice discounts and post-invoice deductions.
3. **Forecast Accuracy Tracking:** Combine actual sold quantities (`fact_sales_monthly`) and monthly forecasts (`fact_forecast_monthly`) in `fact_act_est` to evaluate net error, absolute error, and forecast accuracy by customer.
4. **Reusable Executive Reporting:** Use stored procedures for market badges, top-N customers/markets/products, division rankings, and monthly customer sales.
5. **Market Share Analysis:** Calculate FY 2021 global and regional net sales shares using CTEs and SQL window functions.

---

## Fiscal Calendar Logic

The database uses a **September–August fiscal calendar**:

- **Fiscal year:** `YEAR(DATE_ADD(calendar_date, INTERVAL 4 MONTH))`
  - Example: `2020-09-01` belongs to **FY 2021**.
- **Fiscal quarters** (returned by `get_fiscal_quarter`):
  - **Q1:** September–November
  - **Q2:** December–February
  - **Q3:** March–May
  - **Q4:** June–August

---

## Repository Structure

```text
Advanced-SQL-Business-Analysis/
├── README.md
├── .gitignore
├── sql/
│   ├── 01_schema_tables.sql
│   ├── 02_functions.sql
│   ├── 03_views.sql
│   ├── 04_stored_procedures.sql
│   └── 05_ad_hoc_analysis.sql
├── outputs/
│   ├── market_share.csv
│   ├── market_share_per_region.csv
│   └── screenshots/
└── docs/
    └── architecture_notes.md
```

The `outputs/` directory contains the refreshed FY 2021 market-share CSV exports and the MySQL Workbench result screenshots.

---

## Database Objects

### Tables (11)

**Dimension tables (3):**
- `dim_customer` — Customer master data, including market and region.
- `dim_date` — Calendar date dimension with fiscal-year information.
- `dim_product` — Product hierarchy, including division, segment, category, product, and variant.

**Fact tables (8):**
- `fact_sales_monthly` — Monthly actual sold quantity.
- `fact_forecast_monthly` — Monthly forecast quantity.
- `fact_act_est` — Actuals and estimates at (date, product, customer) grain.
- `fact_gross_price` — Product gross price by fiscal year.
- `fact_manufacturing_cost` — Product manufacturing cost by cost year.
- `fact_pre_invoice_deductions` — Customer pre-invoice discount percentage by fiscal year.
- `fact_post_invoice_deductions` — Post-invoice discounts and other deductions.
- `fact_freight_cost` — Freight and other cost percentages by market and fiscal year.

### User-Defined Functions (2)

- `get_fiscal_year(calendar_date)` — Returns the September–August fiscal year.
- `get_fiscal_quarter(calendar_date)` — Returns fiscal quarter (`Q1`–`Q4`).

### Views (4)

- `gross_sales` — Joins monthly sales with gross prices, customers, and products.
- `sales_preinv_discount` — Adds the pre-invoice discount percentage.
- `sales_postinv_discount` — Calculates post-invoice deductions and net invoice sales.
- `net_sales` — Calculates final net sales after post-invoice deductions.

**Gross-to-net calculation:** Net invoice sales are calculated after applying the pre-invoice discount to gross sales. The final `net_sales` value then applies the post-invoice discount and other deduction percentage. The pre-invoice calculation in `sql/03_views.sql` was corrected so the discount percentage is applied proportionally rather than rounded to a whole number before multiplication.

### Stored Procedures (7)

- `get_forecast_accuracy(in_fiscal_year)` — Net error, absolute error, and forecast accuracy by customer.
- `get_market_badge(in_market, in_fiscal_year, OUT out_badge)` — Assigns a market badge based on sold quantity.
- `get_montly_gross_sales_for_customer(in_customer_codes)` — Monthly gross sales for one or more comma-separated customer codes.
- `get_top_n_customers_by_net_sales(in_market, in_fiscal_year, in_top_n)` — Top N customers in a market by net sales.
- `get_top_n_markets_by_net_sales(in_fiscal_year, in_top_n)` — Top N markets by net sales.
- `get_top_n_product_names_by_net_sales(in_fiscal_year, in_top_n)` — Top N product names by net sales.
- `get_top_n_products_per_division_by_wty_sold(in_fiscal_year, in_top_n)` — Top N products per division by sold quantity using `DENSE_RANK()`.

---

## Updated Analytical Findings — FY 2021

The figures below reflect the refreshed CSV exports in `outputs/`. Net sales amounts are shown in **millions**. Global and regional percentages are calculated within their respective result sets.

### Global Net Sales Share

- **74 customers**
- **Total net sales represented in the export:** approximately **823.90M**
- **Top 3 customers by net sales:**

| Customer | Net Sales (M) | Global Share |
|---|---:|---:|
| Amazon | 109.03 | 13.23% |
| Atliq Exclusive | 79.92 | 9.70% |
| Atliq e Store | 70.31 | 8.53% |

### Regional Net Sales Share

| Region | Customers | Net Sales (M)* | Leading Customer | Leading Share |
|---|---:|---:|---|---:|
| APAC | 38 | 442.00 | Amazon | 12.99% |
| EU | 44 | 200.82 | Atliq e Store | 9.87% |
| LATAM | 3 | 3.16 | Amazon | 48.73% |
| NA | 18 | 177.94 | Amazon | 17.03% |

*Regional totals are summed from the two-decimal customer-level values in the CSV exports, so totals are approximate.

**Other leading customers by region:**
- **APAC:** Atliq Exclusive (11.67%), Atliq e Store (8.36%).
- **EU:** Amazon (9.84%), Atliq Exclusive (6.67%).
- **LATAM:** Atliq e Store (34.49%), Electricalsbea Stores (16.77%).
- **NA:** Atliq Exclusive (8.40%), walmart (7.10%).

The refreshed exports contain **4 regions: APAC, EU, LATAM, NA**.

---

## Output Files & Screenshots

- `outputs/market_share.csv` — FY 2021 global customer-level net sales and percentage share.
- `outputs/market_share_per_region.csv` — FY 2021 customer-level net sales and percentage share within each region.
- `outputs/screenshots/` — MySQL Workbench screenshots documenting the refreshed query and stored-procedure results.

---

## How to Run Locally in MySQL Workbench

1. Open **MySQL Workbench** and connect to a MySQL 8.0+ server.
2. Execute the scripts in this order:
   1. `sql/01_schema_tables.sql` — Creates the `gdb0041` schema and tables.
   2. `sql/02_functions.sql` — Creates the fiscal-year and fiscal-quarter functions.
   3. `sql/03_views.sql` — Creates the gross-to-net sales views.
   4. `sql/04_stored_procedures.sql` — Creates the analytical stored procedures.
3. Load the dataset into the base tables and populate `fact_act_est` from actual sales and forecast data.
4. Run `sql/05_ad_hoc_analysis.sql` to execute the FY 2021 market-share queries and stored-procedure examples.
5. Export the query results to the CSV files in `outputs/` and save result screenshots in `outputs/screenshots/`.

---

## Tools & Techniques

- **Database:** MySQL 8.0+
- **SQL:** Joins, CTEs, aggregate functions, window functions, stored procedures, and user-defined functions
- **Analytics:** Fiscal-year reporting, gross-to-net revenue analysis, forecast accuracy, customer rankings, and market-share analysis
- **Documentation & outputs:** CSV exports and MySQL Workbench screenshots
