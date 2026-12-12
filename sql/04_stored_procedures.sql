-- ============================================================================
-- Stored Procedures for gdb0041
-- ============================================================================

USE `gdb0041`;

DELIMITER $$

DROP PROCEDURE IF EXISTS `get_forecast_accuracy`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_forecast_accuracy`(
    IN in_fiscal_year INT
)
BEGIN
    WITH forecast_err_table AS (
        SELECT 
            s.customer_code,
            SUM((forecast_quantity - sold_quantity)) AS net_err,
            SUM((forecast_quantity - sold_quantity)) * 100 / SUM(forecast_quantity) AS net_err_pct,
            SUM(ABS(forecast_quantity - sold_quantity)) AS abs_err,
            SUM(ABS(forecast_quantity - sold_quantity)) * 100 / SUM(forecast_quantity) AS abs_err_pct
        FROM gdb0041.fact_act_est s
        WHERE s.fiscal_year = in_fiscal_year
        GROUP BY customer_code
    )
    SELECT
        e.*,
        c.customer,
        c.market,
        IF(abs_err_pct > 100, 0, 100 - abs_err_pct) AS forecast_accuracy
    FROM forecast_err_table e
    JOIN dim_customer c USING (customer_code)
    ORDER BY forecast_accuracy DESC;
END$$

DROP PROCEDURE IF EXISTS `get_market_badge`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_market_badge`(
    IN in_market VARCHAR(45),
    IN in_fiscal_year YEAR,
    OUT out_badge VARCHAR(45)
)
BEGIN
    DECLARE qty INT DEFAULT 0;

    -- Set default market to India if empty
    IF in_market = '' THEN 
        SET in_market = 'India';
    END IF;

    -- Retrieve total qty for a given market + fiscal year
    SELECT 
        SUM(sold_quantity) INTO qty
    FROM fact_sales_monthly s
    JOIN dim_customer c ON s.customer_code = c.customer_code 
    WHERE get_fiscal_year(s.date) = in_fiscal_year
      AND c.market = in_market
    GROUP BY c.market;

    -- Determine market badge
    IF qty > 5000000 THEN
        SET out_badge = 'Gold';
    ELSE
        SET out_badge = 'Silver';
    END IF;
END$$

DROP PROCEDURE IF EXISTS `get_montly_gross_sales_for_customer`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_montly_gross_sales_for_customer`(
    IN in_customer_codes TEXT
)
BEGIN
    SELECT
        s.date,
        SUM(ROUND(sold_quantity * g.gross_price, 2)) AS monthly_sales
    FROM fact_sales_monthly s
    JOIN fact_gross_price g
        ON g.fiscal_year = get_fiscal_year(s.date)
       AND g.product_code = s.product_code
    WHERE FIND_IN_SET(s.customer_code, in_customer_codes) > 0
    GROUP BY s.date;
END$$

DROP PROCEDURE IF EXISTS `get_top_n_customers_by_net_sales`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_top_n_customers_by_net_sales`(
    IN in_market VARCHAR(45),
    IN in_fiscal_year INT,
    IN in_top_n INT
)
BEGIN
    SELECT 
        customer, 
        ROUND(SUM(net_sales) / 1000000, 2) AS net_sales_mln
    FROM gdb0041.net_sales s
    JOIN dim_customer c ON s.customer_code = c.customer_code
    WHERE fiscal_year = in_fiscal_year
      AND s.market = in_market
    GROUP BY customer 
    ORDER BY net_sales_mln DESC
    LIMIT in_top_n;
END$$

DROP PROCEDURE IF EXISTS `get_top_n_markets_by_net_sales`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_top_n_markets_by_net_sales`(
    IN in_fiscal_year INT,
    IN in_top_n INT
)
BEGIN
    SELECT 
        market, 
        ROUND(SUM(net_sales) / 1000000, 2) AS net_sales_mln
    FROM gdb0041.net_sales
    WHERE fiscal_year = in_fiscal_year
    GROUP BY market 
    ORDER BY net_sales_mln DESC
    LIMIT in_top_n;
END$$

DROP PROCEDURE IF EXISTS `get_top_n_product_names_by_net_sales`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_top_n_product_names_by_net_sales`(
    IN in_fiscal_year INT,
    IN in_top_n INT
)
BEGIN
    SELECT 
        prod_name AS product_name,
        ROUND(SUM(net_sales) / 1000000, 2) AS net_sales_mln 
    FROM net_sales 
    WHERE fiscal_year = in_fiscal_year
    GROUP BY product_name
    ORDER BY net_sales_mln DESC
    LIMIT in_top_n;
END$$

DROP PROCEDURE IF EXISTS `get_top_n_products_per_division_by_wty_sold`$$
DROP PROCEDURE IF EXISTS `get_top_n_products_per_division_by_qty_sold`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_top_n_products_per_division_by_qty_sold`(
    IN in_fiscal_year INT,
    IN in_top_n INT
)
BEGIN
    WITH cte1 AS (
        SELECT
            p.division,
            p.product,
            SUM(s.sold_quantity) AS total_qty
        FROM fact_sales_monthly s
        JOIN dim_product p
            ON p.product_code = s.product_code
        WHERE s.fiscal_year = in_fiscal_year
        GROUP BY
            p.division,
            p.product
    ),
    cte2 AS (
        SELECT
            division,
            product,
            total_qty,
            DENSE_RANK() OVER (
                PARTITION BY division
                ORDER BY total_qty DESC
            ) AS drnk
        FROM cte1
    )
    SELECT
        division,
        product,
        total_qty,
        drnk
    FROM cte2
    WHERE drnk <= in_top_n
    ORDER BY division, drnk, product;
END$$

DELIMITER ;
