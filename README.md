# Sales, Deductions & Forecast Analytics | MySQL

A business-focused SQL analytics project built on the `gdb0041` database. It models a gross-to-net sales pipeline, fiscal reporting, forecast accuracy, customer and market rankings, and FY2021 market-share analysis.

The repository includes the SQL implementation, architecture notes, CSV result exports, and MySQL Workbench screenshots.

---

## Project at a Glance

| Area | Implementation |
|---|---|
| Database | MySQL 8.0+ |
| Schema | `gdb0041` |
| Reporting calendar | September–August fiscal year |
| Data model | 3 dimensions and 8 fact tables |
| SQL objects | 2 user-defined functions, 4 views, 7 stored procedures |
| Analytical methods | Joins, CTEs, aggregations, window functions, stored procedures |
| Deliverables | SQL scripts, CSV exports, query-result screenshots |

## Business Objectives

1. **Create consistent fiscal reporting** using a September–August financial year.
2. **Build a gross-to-net sales pipeline** that applies pre-invoice discounts and post-invoice deductions.
3. **Measure forecast performance** by comparing actual sales with forecast quantities.
4. **Support business decisions** with reusable market, customer, and product ranking procedures.
5. **Understand sales contribution** through global and regional net-sales share analysis.

## Data Model

The database is organized into dimension and fact tables.

### Dimension tables

| Table | Purpose |
|---|---|
| `dim_customer` | Customer attributes, market, channel, platform, and region |
| `dim_date` | Calendar dates and fiscal-year attributes |
| `dim_product` | Product, category, segment, and division hierarchy |

### Fact tables

| Table | Purpose |
|---|---|
| `fact_sales_monthly` | Actual monthly sold quantities |
| `fact_forecast_monthly` | Monthly forecast quantities |
| `fact_act_est` | Actual and forecast quantities at date, product, and customer grain |
| `fact_gross_price` | Product gross prices by fiscal year |
| `fact_manufacturing_cost` | Product manufacturing costs by cost year |
| `fact_pre_invoice_deductions` | Customer pre-invoice discount rates by fiscal year |
| `fact_post_invoice_deductions` | Post-invoice discounts and other deduction rates |
| `fact_freight_cost` | Freight and other cost percentages by market and fiscal year |

## Fiscal Calendar

The project follows a **September–August fiscal year**.

- Fiscal year is derived using `YEAR(DATE_ADD(date, INTERVAL 4 MONTH))`.
- September–November: **Q1**
- December–February: **Q2**
- March–May: **Q3**
- June–August: **Q4**

For example, **1 September 2020** belongs to **FY2021**.

## Gross-to-Net Sales Pipeline

The views are designed as a sequence of transformations:

`gross_sales` → `sales_preinv_discount` → `sales_postinv_discount` → `net_sales`

| View | Responsibility |
|---|---|
| `gross_sales` | Combines sold quantities, gross prices, customers, and products |
| `sales_preinv_discount` | Adds the pre-invoice discount rate |
| `sales_postinv_discount` | Applies pre-invoice and post-invoice deductions |
| `net_sales` | Exposes final net sales for downstream analysis |

**Calculation concept**

- Gross sales = sold quantity × gross price per item
- Net invoice sales = gross sales × (1 − pre-invoice discount rate)
- Net sales = net invoice sales × (1 − post-invoice deduction rate)

> **Calculation validation:** The current version of `sql/03_views.sql` in the repository still contains a rounding issue in the pre-invoice calculation. The multiplier is rounded to zero decimal places before multiplication, which can remove the discount. The expression should preserve the fractional multiplier, for example:
>
> ```sql
> ROUND((1 - s.pre_invoice_discount_pct) * s.gross_price_total, 2)
> ```
>
> This is documented here because the SQL file has not been changed as part of this README-only task. Re-run the dependent views and exports after correcting the source expression before treating the sales figures as final.

## SQL Objects

### User-defined functions

| Function | Description |
|---|---|
| `get_fiscal_year(calendar_date)` | Returns the September–August fiscal year |
| `get_fiscal_quarter(calendar_date)` | Returns the fiscal quarter from Q1 to Q4 |

### Views

- `gross_sales`
- `sales_preinv_discount`
- `sales_postinv_discount`
- `net_sales`

### Stored procedures

| Procedure | Purpose |
|---|---|
| `get_forecast_accuracy` | Calculates forecast error and forecast accuracy by customer |
| `get_market_badge` | Assigns a badge based on market sales quantity |
| `get_montly_gross_sales_for_customer` | Returns monthly gross sales for supplied customer codes |
| `get_top_n_customers_by_net_sales` | Ranks customers within a market by net sales |
| `get_top_n_markets_by_net_sales` | Ranks markets by net sales |
| `get_top_n_product_names_by_net_sales` | Ranks product names by net sales |
| `get_top_n_products_per_division_by_wty_sold` | Ranks products within each division by quantity sold |

## FY2021 Market-Share Results

The following values are summarized from the CSV files in `outputs/`. Net sales are expressed in **millions**. Percentages are based on the rounded, customer-level values exported by the SQL queries.

### Global customer share

- **74 customer records**
- **Total net sales in the export:** approximately **823.90M**

| Customer | Net Sales (M) | Share |
|---|---:|---:|
| Amazon | 109.03 | 13.23% |
| Atliq Exclusive | 79.92 | 9.70% |
| Atliq e Store | 70.31 | 8.53% |

### Regional share

| Region | Customer-region records | Net Sales (M)* | Leading customer | Share |
|---|---:|---:|---|---:|
| APAC | 38 | 442.00 | Amazon | 12.99% |
| EU | 44 | 200.82 | Atliq e Store | 9.87% |
| LATAM | 3 | 3.16 | Amazon | 48.73% |
| NA | 18 | 177.94 | Amazon | 17.03% |

*Regional totals are calculated from the two-decimal values in the CSV export and are therefore approximate. The regional file contains 103 customer-region records across four regions.

**Other leading customers by region**

- **APAC:** Atliq Exclusive (11.67%), Atliq e Store (8.36%).
- **EU:** Amazon (9.84%), Atliq Exclusive (6.67%).
- **LATAM:** Atliq e Store (34.49%), Electricalsbea Stores (16.77%).
- **NA:** Atliq Exclusive (8.40%), walmart (7.10%).

> **Important:** These CSV figures are a record of the files currently committed to the repository. Because the pre-invoice calculation in `sql/03_views.sql` still needs the correction described above, regenerate the CSVs after fixing the view before using these figures as final business results.

## Query Results & Screenshots

The screenshots below are stored in `outputs/Screenshot/`.

### Market-share analysis

**Global customer net-sales share**

![Global net-sales share](<outputs/Screenshot/net_sales_pct_(global).png>)

**Regional customer net-sales share**

![Regional net-sales share](outputs/Screenshot/net_sales_pct_per_region.png)

### Stored procedure results

| Analysis | Screenshot |
|---|---|
| Forecast accuracy | [View result](outputs/Screenshot/get_forecast_accuracy.png) |
| Market badge | [View result](outputs/Screenshot/get_market_badge.png) |
| Monthly gross sales by customer | [View result](outputs/Screenshot/get_montly_gross_sales_for_customer.png) |
| Top customers by net sales | [View result](outputs/Screenshot/get_top_n_customers_by_net_sales.png) |
| Top markets by net sales | [View result](outputs/Screenshot/get_top_n_markets_by_net_sales.png) |
| Top product names by net sales | [View result](outputs/Screenshot/get_top_n_product_names_by_net_sales.png) |
| Top products per division by quantity sold | [View result](outputs/Screenshot/get_top_n_products_per_division_by_wty_sold.png) |

## Repository Structure

```text
Advanced-SQL-Business-Analysis/
├── README.md
├── .gitignore
├── docs/
│   └── architecture_notes.md
├── outputs/
│   ├── market_share.csv
│   ├── market_share_per_region.csv
│   └── Screenshot/
│       ├── get_forecast_accuracy.png
│       ├── get_market_badge.png
│       ├── get_montly_gross_sales_for_customer.png
│       ├── get_top_n_customers_by_net_sales.png
│       ├── get_top_n_markets_by_net_sales.png
│       ├── get_top_n_product_names_by_net_sales.png
│       ├── get_top_n_products_per_division_by_wty_sold.png
│       ├── net_sales_pct_(global).png
│       └── net_sales_pct_per_region.png
└── sql/
    ├── 01_schema_tables.sql
    ├── 02_functions.sql
    ├── 03_views.sql
    ├── 04_stored_procedures.sql
    └── 05_ad_hoc_analysis.sql
```

## Run the Project

### Prerequisites

- MySQL Server 8.0 or later
- MySQL Workbench or another MySQL client
- The source dataset required to populate the dimension and fact tables

### Execution order

1. Run `sql/01_schema_tables.sql` to create the database and tables.
2. Import the source data into the dimension and fact tables.
3. Run `sql/02_functions.sql` to create the fiscal functions.
4. Correct and validate the gross-to-net calculation in `sql/03_views.sql`, then run the script to create the views.
5. Run `sql/04_stored_procedures.sql` to create the stored procedures.
6. Populate `fact_act_est` with actual and forecast quantities for forecast analysis.
7. Run `sql/05_ad_hoc_analysis.sql` to execute the market-share queries and sample procedure calls.
8. Export query results to CSV and save Workbench result screenshots in `outputs/Screenshot/`.

**Environment note:** The SQL scripts specify `DEFINER = 'root'@'localhost'` for several objects. If your MySQL account is different, adjust the definers or create the objects with an account that has the required privileges.

## Review Notes

A source-level review of the repository identified two SQL items that should be resolved before calling the project fully validated:

1. **Pre-invoice discount calculation:** `sql/03_views.sql` still uses `ROUND((1 - pre_invoice_discount_pct), 0)` before multiplying by gross sales. This rounds the multiplier to a whole number and does not preserve the discount fraction.
2. **Division ranking query:** `sql/04_stored_procedures.sql` selects `p.division` and `p.product` but groups only by `p.product` in `get_top_n_products_per_division_by_wty_sold`. Group by both `p.division` and `p.product` to make the query compatible with `ONLY_FULL_GROUP_BY`.

The architecture note in `docs/architecture_notes.md` also describes the pre-invoice rounding issue and should be reconciled with the final SQL after that correction is made. Its statement that the regional CSV contains 18 rows with a NULL region does not match the CSV currently committed: the file contains 103 records across APAC, EU, LATAM, and NA, with no blank region values. The README documents these findings; it does not claim that the SQL itself has been changed or executed in this review.

## Tools & Techniques

- **Database:** MySQL 8.0+
- **SQL:** Relational joins, CTEs, aggregate functions, window functions, views, stored procedures, and user-defined functions
- **Analytics:** Fiscal reporting, gross-to-net revenue analysis, forecast accuracy, top-N rankings, and market-share analysis
- **Workflow:** MySQL Workbench, CSV exports, Git, and GitHub
