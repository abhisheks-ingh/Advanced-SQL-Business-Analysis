# GDB0041 Sales, Deductions & Forecast Analytics (MySQL)

An end-to-end SQL analytics and data warehousing project built on MySQL schema **`gdb0041`**. The project models monthly sales, gross-to-net pricing deductions, forecast accuracy, top-N business rankings, and FY 2021 global/regional market share analysis.

---

## Business Problem & Objectives
1. **Standardize Fiscal Reporting**: Align calendar dates to a **September–August fiscal year** across all fact and dimension tables using three complementary approaches (dimension table, User-Defined Functions, and schema-level generated columns for query efficiency).
2. **Gross-to-Net Revenue Waterfall**: Build modular SQL views (`gross_sales` -> `sales_preinv_discount` -> `sales_postinv_discount` -> `net_sales`) to track gross revenue, pre-invoice discounts, post-invoice deductions, and net sales.
3. **Forecast Accuracy Tracking**: Consolidate actual sold quantities (`fact_sales_monthly`) and monthly forecasts (`fact_forecast_monthly`) into `fact_act_est` to evaluate net error, absolute error, and forecast accuracy percentage by customer.
4. **Automated Executive Reporting**: Encapsulate recurring business questions (market badges, top-N customers/markets/products, division rankings, monthly customer sales) into reusable MySQL Stored Procedures.
5. **Market Share Analysis**: Compute FY 2021 global and regional net sales share percentages using Common Table Expressions (CTEs) and SQL Window Functions (`OVER()`).

---

## Fiscal Calendar Logic
This database operates on a **September–August fiscal calendar** (shifting calendar dates forward by 4 months):
- **Fiscal Year**: `YEAR(DATE_ADD(calendar_date, INTERVAL 4 MONTH))`
  - Example: `2020-09-01` belongs to **FY 2021**.
- **Fiscal Quarters (`get_fiscal_quarter`)**:
  - **Q1**: September, October, November (`9, 10, 11`)
  - **Q2**: December, January, February (`12, 1, 2`)
  - **Q3**: March, April, May (`3, 4, 5`)
  - **Q4**: June, July, August (`6, 7, 8`)

---

## Repository Structure

```text
gdb0041-sales-analytics/
├── README.md                          # Project documentation & setup guide
├── .gitignore                         # Standard OS and IDE ignore rules
├── sql/
│   ├── 01_schema_tables.sql           # DDL for all 11 dimension & fact tables
│   ├── 02_functions.sql               # User-Defined Functions (fiscal year & quarter)
│   ├── 03_views.sql                   # Gross-to-net pricing & deduction views
│   ├── 04_stored_procedures.sql       # 7 parameterized analytical stored procedures
│   └── 05_ad_hoc_analysis.sql         # FY 2021 market share queries & procedure calls
├── outputs/
│   ├── market_share.csv               # FY 2021 global net sales % share export
│   ├── market_share_per_region.csv    # FY 2021 regional net sales % share export
│   └── screenshots/                   # MySQL Workbench schema & result screenshots
└── docs/
    └── architecture_notes.md          # Design decisions & SQL edge-case notes
```

---

## Database Objects Inventory

### 1. Tables (11 Total)
- **Dimension Tables (3)**:
  - `dim_customer` — Customer master data (`customer_code`, `customer`, `platform`, `channel`, `market`, `sub_zone`, `region`)
  - `dim_date` *(Created)* — Calendar date dimension with generated `fiscal_year`
  - `dim_product` — Product hierarchy (`product_code`, `division`, `segment`, `category`, `product`, `variant`)
- **Fact Tables (8)**:
  - `fact_sales_monthly` — Monthly actual `sold_quantity` with generated `fiscal_year`
  - `fact_forecast_monthly` — Monthly `forecast_quantity`
  - `fact_act_est` *(Created)* — Consolidated actuals (`sold_quantity`) and estimates (`forecast_quantity`) at `(date, product_code, customer_code)` grain
  - `fact_gross_price` — Product `gross_price` by `fiscal_year`
  - `fact_manufacturing_cost` — Product `manufacturing_cost` by `cost_year`
  - `fact_pre_invoice_deductions` — Customer `pre_invoice_discount_pct` by `fiscal_year`
  - `fact_post_invoice_deductions` — `discounts_pct` and `other_deductions_pct` by customer, product, and date
  - `fact_freight_cost` — `freight_pct` and `other_cost_pct` by `market` and `fiscal_year`

### 2. User-Defined Functions (2)
- `get_fiscal_year(calendar_date)` — Returns fiscal year integer (`YEAR(DATE_ADD(calendar_date, INTERVAL 4 MONTH))`)
- `get_fiscal_quarter(calendar_date)` — Returns fiscal quarter string (`Q1`–`Q4`)

### 3. Views (4)
- `gross_sales` — Joins monthly sales with gross prices, customers, and products
- `sales_preinv_discount` — Adds `pre_invoice_discount_pct` to gross sales
- `sales_postinv_discount` — Computes `post_invoice_discount_pct` and `net_invoice_sales`
- `net_sales` — Computes final `net_sales` after post-invoice deductions

### 4. Stored Procedures (7)
- `get_forecast_accuracy(in_fiscal_year)` — Calculates net error, absolute error, and forecast accuracy % per customer
- `get_market_badge(in_market, in_fiscal_year, OUT out_badge)` — Assigns `Gold` (`> 5,000,000` units) or `Silver` badge to a market (defaults empty market to `India`)
- `get_montly_gross_sales_for_customer(in_customer_codes)` — Monthly gross sales trend for one or more comma-separated customer codes
- `get_top_n_customers_by_net_sales(in_market, in_fiscal_year, in_top_n)` — Top N customers in a market by net sales (in millions)
- `get_top_n_markets_by_net_sales(in_fiscal_year, in_top_n)` — Top N markets globally by net sales (in millions)
- `get_top_n_product_names_by_net_sales(in_fiscal_year, in_top_n)` — Top N product names by net sales (in millions)
- `get_top_n_products_per_division_by_wty_sold(in_fiscal_year, in_top_n)` — Top N products per division ranked by `DENSE_RANK()` on total sold quantity

---

## Key Analytical Findings (FY 2021)

- **Market Badge (`India`, FY 2021)**: `Gold` (> 5M units sold)
- **Top 3 Markets by Net Sales**:
  1. **India**: `278.04M`
  2. **USA**: `170.91M`
  3. **South Korea**: `84.53M`
- **Top 3 Customers in India by Net Sales**:
  1. **Amazon**: `39.94M`
  2. **Atliq Exclusive**: `29.16M`
  3. **Flipkart**: `18.74M`
- **Top 3 Products by Net Sales**:
  1. **AQ BZ Allin1**: `44.16M`
  2. **AQ Qwerty**: `36.45M`
  3. **AQ Trigger**: `35.28M`
- **Global Net Sales Share (74 Customers, `1,078.27M` Total)**:
  - **Amazon**: `144.56M` (`13.41%`)
  - **Atliq e Store**: `90.81M` (`8.42%`)
  - **Atliq Exclusive**: `90.40M` (`8.38%`)
- **Regional Net Sales Share**:
  - **APAC** (`579.32M` across 38 rows): Led by Amazon (`13.06%`), Atliq Exclusive (`10.23%`), and Atliq e Store (`8.15%`)
  - **EU** (`263.24M` across 44 rows): Led by Atliq e Store (`9.94%`), Amazon (`9.92%`), and Atliq Exclusive (`5.62%`)
  - **LATAM** (`4.27M` across 3 rows): Led by Amazon (`47.54%`), Atliq e Store (`36.30%`), and Electricalsbea Stores (`16.16%`)

---

## How to Run Locally in MySQL Workbench
1. Open **MySQL Workbench** and connect to your MySQL 8.0+ server.
2. Execute the scripts in `sql/` in order:
   - `sql/01_schema_tables.sql` (creates `gdb0041` schema and tables if starting fresh)
   - `sql/02_functions.sql`
   - `sql/03_views.sql`
   - `sql/04_stored_procedures.sql`
3. Load your dataset into the base tables and populate `fact_act_est` from `fact_sales_monthly` and `fact_forecast_monthly`.
4. Run queries and procedure calls from `sql/05_ad_hoc_analysis.sql`.
