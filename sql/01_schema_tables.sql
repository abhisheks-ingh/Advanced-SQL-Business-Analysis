-- ============================================================================
-- Schema & Table Definitions for gdb0041
-- Reconstructed from MySQL Workbench Table Inspector definitions
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `gdb0041`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE `gdb0041`;

-- ----------------------------------------------------------------------------
-- Dimension Tables
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `dim_customer` (
  `customer_code` INT UNSIGNED NOT NULL,
  `customer` VARCHAR(150) NOT NULL,
  `platform` VARCHAR(45) NOT NULL,
  `channel` VARCHAR(45) NOT NULL,
  `market` VARCHAR(45) DEFAULT NULL,
  `sub_zone` VARCHAR(45) DEFAULT NULL,
  `region` VARCHAR(45) DEFAULT NULL,
  PRIMARY KEY (`customer_code`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;

CREATE TABLE IF NOT EXISTS `dim_date` (
  `calendar_date` DATE NOT NULL,
  `fiscal_year` YEAR GENERATED ALWAYS AS (YEAR((`calendar_date` + INTERVAL 4 MONTH))) VIRTUAL,
  PRIMARY KEY (`calendar_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `dim_product` (
  `product_code` VARCHAR(45) NOT NULL,
  `division` VARCHAR(45) NOT NULL,
  `segment` VARCHAR(45) NOT NULL,
  `category` VARCHAR(45) NOT NULL,
  `product` VARCHAR(200) NOT NULL,
  `variant` VARCHAR(45) DEFAULT NULL,
  PRIMARY KEY (`product_code`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;

-- ----------------------------------------------------------------------------
-- Fact Tables
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `fact_sales_monthly` (
  `date` DATE NOT NULL,
  `fiscal_year` YEAR GENERATED ALWAYS AS (YEAR((`date` + INTERVAL 4 MONTH))) VIRTUAL,
  `product_code` VARCHAR(45) NOT NULL,
  `customer_code` INT UNSIGNED NOT NULL,
  `sold_quantity` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`date`, `product_code`, `customer_code`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;

CREATE TABLE IF NOT EXISTS `fact_forecast_monthly` (
  `date` DATE NOT NULL,
  `fiscal_year` YEAR DEFAULT NULL,
  `product_code` VARCHAR(45) NOT NULL,
  `customer_code` INT NOT NULL,
  `forecast_quantity` INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;

CREATE TABLE IF NOT EXISTS `fact_act_est` (
  `date` DATE NOT NULL,
  `fiscal_year` YEAR GENERATED ALWAYS AS (YEAR((`date` + INTERVAL 4 MONTH))) VIRTUAL,
  `product_code` VARCHAR(45) NOT NULL DEFAULT '',
  `customer_code` INT NOT NULL DEFAULT 0,
  `sold_quantity` INT DEFAULT NULL,
  `forecast_quantity` INT DEFAULT NULL,
  PRIMARY KEY (`date`, `product_code`, `customer_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `fact_gross_price` (
  `product_code` VARCHAR(45) NOT NULL,
  `fiscal_year` YEAR NOT NULL,
  `gross_price` DECIMAL(15,4) UNSIGNED NOT NULL,
  PRIMARY KEY (`product_code`, `fiscal_year`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;

CREATE TABLE IF NOT EXISTS `fact_manufacturing_cost` (
  `product_code` VARCHAR(45) NOT NULL,
  `cost_year` YEAR NOT NULL,
  `manufacturing_cost` DECIMAL(15,4) UNSIGNED NOT NULL,
  PRIMARY KEY (`product_code`, `cost_year`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;

CREATE TABLE IF NOT EXISTS `fact_pre_invoice_deductions` (
  `customer_code` INT UNSIGNED NOT NULL,
  `fiscal_year` YEAR NOT NULL,
  `pre_invoice_discount_pct` DECIMAL(5,4) NOT NULL,
  PRIMARY KEY (`customer_code`, `fiscal_year`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;

CREATE TABLE IF NOT EXISTS `fact_post_invoice_deductions` (
  `customer_code` INT UNSIGNED NOT NULL,
  `product_code` VARCHAR(45) NOT NULL,
  `date` DATE NOT NULL,
  `discounts_pct` DECIMAL(5,4) NOT NULL,
  `other_deductions_pct` DECIMAL(5,4) NOT NULL,
  PRIMARY KEY (`customer_code`, `product_code`, `date`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;

CREATE TABLE IF NOT EXISTS `fact_freight_cost` (
  `market` VARCHAR(45) NOT NULL,
  `fiscal_year` YEAR NOT NULL,
  `freight_pct` DECIMAL(5,4) UNSIGNED NOT NULL,
  `other_cost_pct` DECIMAL(5,4) UNSIGNED NOT NULL,
  PRIMARY KEY (`market`, `fiscal_year`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_bin;
