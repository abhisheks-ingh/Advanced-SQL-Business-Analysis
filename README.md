# Sales, Deductions & Forecast Analytics | MySQL

A business-focused SQL analytics project built on the `gdb0041` database. The project models a gross-to-net sales pipeline, fiscal reporting, forecast accuracy, customer and market rankings, and FY2021 market-share analysis.

The repository brings together the database scripts, architecture documentation, CSV outputs, and MySQL Workbench screenshots.

---

## Project Overview

| Area | Details |
|---|---|
| Database | MySQL 8.0+ |
| Schema | `gdb0041` |
| Fiscal calendar | September–August |
| Data model | 3 dimension tables and 8 fact tables |
| SQL objects | 2 user-defined functions, 4 views, 7 stored procedures |
| Techniques | Joins, CTEs, aggregations, window functions, views, stored procedures |
| Outputs | CSV analysis files and query-result screenshots |

## Business Objectives

1. Standardize reporting around a September–August fiscal year.
2. Calculate gross sales, pre-invoice discounts, post-invoice deductions, and net sales.
3. Measure forecast performance by comparing actual and forecast quantities.
4. Rank customers, markets, and products using reusable SQL procedures.
5. Analyze global and regional customer contribution to net sales.

## Data Model

### Dimension tables

| Table | Description |
|---|---|
| `dim_customer` | Customer, market, channel, platform, and region attributes |
| `dim_date` | Calendar dates and fiscal-year attributes |
| `dim_product` | Product, category, segment, and division hierarchy |

### Fact tables

| Table | Description |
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

The project uses a September–August fiscal year.

- Fiscal year: `YEAR(DATE_ADD(date, INTERVAL 4 MONTH))`
- Q1: September–November
- Q2: December–February
- Q3: March–May
- Q4: June–August

For example, 1 September 2020 belongs to FY2021.

## Gross-to-Net Sales Pipeline

The reporting views form the following transformation sequence:

`gross_sales` → `sales_preinv_discount` → `sales_postinv_discount` → `net_sales`

| View | Purpose |
|---|---|
| `gross_sales` | Combines sold quantities, gross prices, customers, and products |
| `sales_preinv_discount` | Adds the pre-invoice discount rate |
| `sales_postinv_discount` | Calculates net invoice sales and adds post-invoice deductions |
| `net_sales` | Applies post-invoice deductions to produce net sales |

**Core calculations**

- Gross sales = sold quantity × gross price per item
- Net invoice sales = gross sales × (1 − pre-invoice discount rate)
- Net sales = net invoice sales × (1 − post-invoice deduction rate)

## SQL Objects

### User-defined functions

| Function | Description |
|---|---|
| `get_fiscal_year(calendar_date)` | Returns the September–August fiscal year |
| `get_fiscal_quarter(calendar_date)` | Returns the fiscal quarter |

### Views

- `gross_sales`
- `sales_preinv_discount`
- `sales_postinv_discount`
- `net_sales`

### Stored procedures

| Procedure | Purpose |
|---|---|
| `get_forecast_accuracy` | Calculates forecast performance by customer |
| `get_market_badge` | Assigns a badge based on market sales quantity |
| `get_montly_gross_sales_for_customer` | Returns monthly gross sales for selected customer codes |
| `get_top_n_customers_by_net_sales` | Returns the leading customers in a market |
| `get_top_n_markets_by_net_sales` | Ranks markets by net sales |
| `get_top_n_product_names_by_net_sales` | Ranks product names by net sales |
| `get_top_n_products_per_division_by_qty_sold` | Ranks products by quantity sold within each division |

The division-level product ranking uses a fiscal-year filter and ranks products independently within each division. Tied products share the same rank.

## FY2021 Market-Share Analysis

The following summary reflects the CSV files in `outputs/`. Net sales are expressed in millions; percentages use the exported customer-level values.

### Global customer share

- 74 customer records
- Total net sales in the export: approximately 823.90M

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

*Regional totals are approximate sums of the two-decimal values in the CSV export. The regional file contains 103 customer-region records across four regions.

**Other leading customers by region**

- APAC: Atliq Exclusive (11.67%), Atliq e Store (8.36%).
- EU: Amazon (9.84%), Atliq Exclusive (6.67%).
- LATAM: Atliq e Store (34.49%), Electricalsbea Stores (16.77%).
- NA: Atliq Exclusive (8.40%), walmart (7.10%).

## Query Results & Screenshots

Screenshots are stored in `outputs/Screenshot/`.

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
| Top products per division by quantity sold | [View result](outputs/Screenshot/get_top_n_products_per_division_by_qty_sold.png) |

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
│       ├── get_top_n_products_per_division_by_qty_sold.png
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
4. Run `sql/03_views.sql` to create the gross-to-net reporting views.
5. Run `sql/04_stored_procedures.sql` to create the stored procedures.
6. Populate `fact_act_est` with actual and forecast quantities for forecast analysis.
7. Run `sql/05_ad_hoc_analysis.sql` to execute the market-share queries and sample procedure calls.
8. Export query results to CSV and save Workbench screenshots in `outputs/Screenshot/`.

**Environment note:** Several SQL objects specify `DEFINER = 'root'@'localhost'`. When using a different MySQL account, configure the object definers and required privileges for that environment.

## Tools & Techniques

- **Database:** MySQL 8.0+
- **SQL:** Relational joins, CTEs, aggregate functions, window functions, views, stored procedures, and user-defined functions
- **Analytics:** Fiscal reporting, gross-to-net revenue analysis, forecast accuracy, top-N rankings, and market-share analysis
- **Workflow:** MySQL Workbench, CSV exports, Git, and GitHub
