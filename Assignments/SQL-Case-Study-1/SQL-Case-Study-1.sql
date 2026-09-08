-- FactTable
-- Date, ProductID, Profit, Sales, Margin, COGS, Total Expenses,
-- Marketing, Inventory, Budget Profit, Budget COGS, Budget Margin,
-- Budget Sales, Area Code

-- ProductTable
-- Product Type, Product, ProductID, Type

-- LocationTable
-- Area Code, State, Market, Market Size

SELECT COUNT(DISTINCT `State`) AS number_of_states
FROM LocationTable;

SELECT COUNT(*) AS regular_product_count
FROM ProductTable
WHERE LOWER(`Type`) = 'regular';

SELECT SUM(`Marketing`) AS total_marketing_spend
FROM FactTable
WHERE `ProductID` = 1;

SELECT MIN(`Sales`) AS minimum_sales
FROM FactTable;

SELECT MAX(`COGS`) AS maximum_cogs
FROM FactTable;

SELECT *
FROM ProductTable
WHERE LOWER(`Product Type`) = 'coffee';

SELECT *
FROM FactTable
WHERE `Total Expenses` > 40;

SELECT AVG(`Sales`) AS average_sales
FROM FactTable
WHERE `Area Code` = 719;

SELECT SUM(f.`Profit`) AS colorado_total_profit
FROM FactTable AS f
JOIN LocationTable AS l
  ON l.`Area Code` = f.`Area Code`
WHERE LOWER(l.`State`) = 'colorado';

SELECT
    `ProductID`,
    AVG(`Inventory`) AS average_inventory
FROM FactTable
GROUP BY `ProductID`
ORDER BY `ProductID`;

SELECT DISTINCT `State`
FROM LocationTable
ORDER BY `State` ASC;

SELECT
    `ProductID`,
    AVG(`Budget Profit`) AS average_budget_profit,
    AVG(`Budget Margin`) AS average_budget_margin
FROM FactTable
GROUP BY `ProductID`
HAVING AVG(`Budget Margin`) > 100
ORDER BY `ProductID`;

SELECT
    `ProductID`,
    AVG(`Budget Sales`) AS average_budget_sales,
    AVG(`Budget Margin`) AS average_budget_margin
FROM FactTable
GROUP BY `ProductID`
HAVING AVG(`Budget Margin`) > 100
ORDER BY `ProductID`;

SELECT SUM(`Sales`) AS total_sales
FROM FactTable
WHERE `Date` = '2010-01-01';

SELECT
    `Date`,
    `ProductID`,
    AVG(`Total Expenses`) AS average_total_expense
FROM FactTable
GROUP BY `Date`, `ProductID`
ORDER BY `Date`, `ProductID`;

SELECT
    f.`Date` AS date,
    f.`ProductID` AS product_id,
    p.`Product Type` AS product_type,
    p.`Product` AS product,
    f.`Sales` AS sales,
    f.`Profit` AS profit,
    l.`State` AS state,
    f.`Area Code` AS area_code
FROM FactTable AS f
JOIN ProductTable AS p
  ON p.`ProductID` = f.`ProductID`
JOIN LocationTable AS l
  ON l.`Area Code` = f.`Area Code`;

SELECT
    `Date`,
    `ProductID`,
    `Sales`,
    DENSE_RANK() OVER (ORDER BY `Sales` DESC) AS sales_rank
FROM FactTable
ORDER BY sales_rank, `Sales` DESC;

SELECT
    l.`State` AS state,
    SUM(f.`Profit`) AS total_profit,
    SUM(f.`Sales`) AS total_sales
FROM FactTable AS f
JOIN LocationTable AS l
  ON l.`Area Code` = f.`Area Code`
GROUP BY l.`State`
ORDER BY l.`State`;

SELECT
    l.`State` AS state,
    p.`Product` AS product,
    SUM(f.`Profit`) AS total_profit,
    SUM(f.`Sales`) AS total_sales
FROM FactTable AS f
JOIN ProductTable AS p
  ON p.`ProductID` = f.`ProductID`
JOIN LocationTable AS l
  ON l.`Area Code` = f.`Area Code`
GROUP BY l.`State`, p.`Product`
ORDER BY l.`State`, p.`Product`;

SELECT
    `Date`,
    `ProductID`,
    `Sales` AS current_sales,
    ROUND(`Sales` * 1.05, 2) AS increased_sales
FROM FactTable;

SELECT
    f.`ProductID` AS product_id,
    p.`Product Type` AS product_type,
    f.`Profit` AS maximum_profit
FROM FactTable AS f
JOIN ProductTable AS p
  ON p.`ProductID` = f.`ProductID`
WHERE f.`Profit` = (SELECT MAX(`Profit`) FROM FactTable);

DELIMITER $$

CREATE PROCEDURE GetProductsByType(IN input_product_type VARCHAR(100))
BEGIN
    SELECT
        `Product Type` AS product_type,
        `Product`,
        `ProductID`,
        `Type`
    FROM ProductTable
    WHERE LOWER(`Product Type`) = LOWER(input_product_type);
END$$

DELIMITER ;

-- Example call:
CALL GetProductsByType('Coffee');

SELECT
    `Date`,
    `ProductID`,
    `Total Expenses` AS total_expenses,
    `Profit`,
    CASE
        WHEN `Profit` >= 0 THEN 'Profit'
        ELSE 'Loss'
    END AS profit_or_loss
FROM FactTable
WHERE `Total Expenses` < 60;

SELECT
    YEAR(`Date`) AS sales_year,
    WEEK(`Date`, 3) AS sales_week,
    `Date`,
    `ProductID`,
    SUM(`Sales`) AS weekly_sales,
    CASE
        WHEN `Date` IS NULL AND `ProductID` IS NULL THEN 'Grand total'
        WHEN `ProductID` IS NULL THEN 'Week subtotal'
        ELSE 'Date and product detail'
    END AS row_level
FROM FactTable
GROUP BY
    YEAR(`Date`),
    WEEK(`Date`, 3),
    `Date`,
    `ProductID` WITH ROLLUP;

-- UNION: all distinct area codes appearing in either table
SELECT `Area Code` AS area_code
FROM FactTable
UNION
SELECT `Area Code` AS area_code
FROM LocationTable;

-- INTERSECT: area codes appearing in both tables
SELECT `Area Code` AS area_code
FROM FactTable
INTERSECT
SELECT `Area Code` AS area_code
FROM LocationTable;

SELECT DISTINCT f.`Area Code` AS area_code
FROM FactTable AS f
JOIN LocationTable AS l
  ON l.`Area Code` = f.`Area Code`;

DELIMITER $$

CREATE FUNCTION GetProductCountByType(input_product_type VARCHAR(100))
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE product_count INT;

    SELECT COUNT(*)
      INTO product_count
    FROM ProductTable
    WHERE LOWER(`Product Type`) = LOWER(input_product_type);

    RETURN product_count;
END$$

DELIMITER ;

-- Example use:
SELECT GetProductCountByType('Coffee') AS coffee_product_count;

START TRANSACTION;

SELECT *
FROM ProductTable
WHERE `ProductID` = 1
  AND LOWER(`Product Type`) = 'coffee'
FOR UPDATE;

UPDATE ProductTable
SET `Product Type` = 'Tea'
WHERE `ProductID` = 1
  AND LOWER(`Product Type`) = 'coffee';

-- Verify the temporary change:
SELECT *
FROM ProductTable
WHERE `ProductID` = 1;

-- Undo the change as requested:
ROLLBACK;

-- Verify that the original value is restored:
SELECT *
FROM ProductTable
WHERE `ProductID` = 1;

SELECT
    `Date`,
    `ProductID`,
    `Sales`
FROM FactTable
WHERE `Total Expenses` BETWEEN 100 AND 200
ORDER BY `Date`, `ProductID`;

START TRANSACTION;

-- Preview the rows that will be deleted:
SELECT *
FROM ProductTable
WHERE LOWER(`Type`) = 'regular';

DELETE FROM ProductTable
WHERE LOWER(`Type`) = 'regular';

-- Check the transaction result:
SELECT ROW_COUNT() AS deleted_row_count;

-- Use one of the following, not both:
-- ROLLBACK;  -- undo the deletion
-- COMMIT;    -- permanently apply the deletion

SELECT
    `Product`,
    ASCII(LEFT(`Product`, 1)) AS first_character_ascii
FROM ProductTable;
