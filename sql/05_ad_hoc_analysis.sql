-- ============================================================================
-- Ad-Hoc Analytical Queries & Stored Procedure Execution Calls (gdb0041)
-- ============================================================================

USE `gdb0041`;

-- 1. Net Sales % Share Global (FY 2021)
WITH cte1 AS (
    SELECT 
        customer, 
        ROUND(SUM(net_sales) / 1000000, 2) AS net_sales_mln
    FROM gdb0041.net_sales s
    JOIN dim_customer c ON s.customer_code = c.customer_code
    WHERE fiscal_year = 2021
    GROUP BY customer
)
SELECT 
    *,
    net_sales_mln * 100 / SUM(net_sales_mln) OVER () AS pct
FROM cte1
ORDER BY net_sales_mln DESC;

-- 2. Net Sales % Share Per Region (FY 2021)
WITH cte1 AS (
    SELECT 
        c.customer,
        c.region,
        ROUND(SUM(net_sales) / 1000000, 2) AS net_sales_mln
    FROM gdb0041.net_sales s
    JOIN dim_customer c ON s.customer_code = c.customer_code
    WHERE fiscal_year = 2021
    GROUP BY c.customer, c.region
)
SELECT 
    *,
    net_sales_mln * 100 / SUM(net_sales_mln) OVER (PARTITION BY region) AS pct_shares_region
FROM cte1
ORDER BY region, net_sales_mln DESC;

-- ----------------------------------------------------------------------------
-- Sample Stored Procedure Calls (Verified in MySQL Workbench)
-- ----------------------------------------------------------------------------

CALL gdb0041.get_forecast_accuracy(2021);

SET @out_badge = '0';
CALL gdb0041.get_market_badge('INDIA', 2021, @out_badge);
SELECT @out_badge;

CALL gdb0041.get_montly_gross_sales_for_customer('90002007');
CALL gdb0041.get_top_n_customers_by_net_sales('INDIA', 2021, 3);
CALL gdb0041.get_top_n_markets_by_net_sales(2021, 3);
CALL gdb0041.get_top_n_product_names_by_net_sales(2021, 3);
CALL gdb0041.get_top_n_products_per_division_by_wty_sold(2021, 3);
