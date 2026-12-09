-- ============================================================================
-- User-Defined Functions for gdb0041
-- ============================================================================

USE `gdb0041`;

DELIMITER $$

DROP FUNCTION IF EXISTS `get_fiscal_quarter`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `get_fiscal_quarter`(
    calendar_date DATE
) RETURNS CHAR(2) CHARSET utf8mb4
    DETERMINISTIC
BEGIN
    DECLARE m TINYINT;
    DECLARE qtr CHAR(2);
    SET m = MONTH(calendar_date);

    CASE 
        WHEN m IN (9, 10, 11) THEN
            SET qtr = 'Q1';
        WHEN m IN (12, 1, 2) THEN
            SET qtr = 'Q2';
        WHEN m IN (3, 4, 5) THEN
            SET qtr = 'Q3';
        ELSE 
            SET qtr = 'Q4';
    END CASE;

    RETURN qtr;
END$$

DROP FUNCTION IF EXISTS `get_fiscal_year`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `get_fiscal_year`(
    calendar_date DATE
) RETURNS INT
    DETERMINISTIC
BEGIN
    DECLARE fiscal_year INT;
    SET fiscal_year = YEAR(DATE_ADD(calendar_date, INTERVAL 4 MONTH));
    RETURN fiscal_year;
END$$

DELIMITER ;
