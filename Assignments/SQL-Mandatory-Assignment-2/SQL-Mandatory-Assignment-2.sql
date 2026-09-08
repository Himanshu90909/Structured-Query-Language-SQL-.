-- Assumed table and relevant columns
-- Jomato(
--     RestaurantName,
--     Cuisines,
--     Rating,
--     RestaurantType,
--     AverageCostForTwo
-- );

DELIMITER $$

CREATE FUNCTION AddQuickBites(input_cuisine VARCHAR(255))
RETURNS VARCHAR(255)
DETERMINISTIC
BEGIN
    IF input_cuisine IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN REPLACE(
        input_cuisine,
        'Chicken',
        'Quick Chicken Bites'
    );
END$$

DELIMITER ;

-- Example:
SELECT AddQuickBites('Chicken') AS modified_cuisine;

RETURN REGEXP_REPLACE(
    input_cuisine,
    'Chicken',
    'Quick Chicken Bites',
    1, 0, 'i'
);

SELECT
    RestaurantName AS restaurant_name,
    AddQuickBites(Cuisines) AS cuisine_type,
    Rating AS maximum_rating
FROM Jomato
WHERE Rating = (
    SELECT MAX(Rating)
    FROM Jomato
);

SELECT
    RestaurantName AS restaurant_name,
    Rating AS rating,
    CASE
        WHEN Rating > 4 THEN 'Excellent'
        WHEN Rating > 3.5 AND Rating <= 4 THEN 'Good'
        WHEN Rating > 3 AND Rating <= 3.5 THEN 'Average'
        WHEN Rating < 3 THEN 'Bad'
        ELSE 'Not Classified'
    END AS rating_status
FROM Jomato;

SELECT
    RestaurantName AS restaurant_name,
    Rating AS rating,
    CEIL(Rating) AS ceiling_rating,
    FLOOR(Rating) AS floor_rating,
    ABS(Rating) AS absolute_rating,
    CURRENT_DATE() AS current_date,
    YEAR(CURRENT_DATE()) AS current_year,
    MONTHNAME(CURRENT_DATE()) AS current_month_name,
    DAY(CURRENT_DATE()) AS current_day
FROM Jomato;

SELECT
    RestaurantType AS restaurant_type,
    AVG(AverageCostForTwo) AS total_average_cost
FROM Jomato
GROUP BY RestaurantType WITH ROLLUP;

SELECT
    COALESCE(RestaurantType, 'Grand Total') AS restaurant_type,
    AVG(AverageCostForTwo) AS total_average_cost
FROM Jomato
GROUP BY RestaurantType WITH ROLLUP;
