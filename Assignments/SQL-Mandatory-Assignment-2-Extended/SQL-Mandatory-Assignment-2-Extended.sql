-- Jomato(
--     RestaurantName,
--     RestaurantType,
--     Cuisines,
--     TableBooking,
--     Rating,
--     Area
-- );

DELIMITER $$

CREATE PROCEDURE GetRestaurantsWithTableBooking()
BEGIN
    SELECT
        RestaurantName AS restaurant_name,
        RestaurantType AS restaurant_type,
        Cuisines AS cuisine
    FROM Jomato
    WHERE TableBooking <> 0
       OR LOWER(CAST(TableBooking AS CHAR)) IN ('yes', 'y', 'true');
END$$

DELIMITER ;

-- Execute the procedure:
CALL GetRestaurantsWithTableBooking();

WHERE TableBooking <> 0;

START TRANSACTION;

UPDATE Jomato
SET Cuisines = 'Cafeteria'
WHERE LOWER(Cuisines) = 'cafe';

-- Check the temporary result before undoing the change:
SELECT *
FROM Jomato
WHERE LOWER(Cuisines) = 'cafeteria';

-- Undo the update:
ROLLBACK;

-- Confirm that the original Cafe values are restored:
SELECT *
FROM Jomato
WHERE LOWER(Cuisines) = 'cafe';

WITH area_ratings AS (
    SELECT
        Area AS area,
        AVG(Rating) AS average_rating
    FROM Jomato
    GROUP BY Area
), ranked_areas AS (
    SELECT
        area,
        average_rating,
        ROW_NUMBER() OVER (
            ORDER BY average_rating DESC, area ASC
        ) AS row_number
    FROM area_ratings
)
SELECT
    row_number,
    area,
    average_rating
FROM ranked_areas
WHERE row_number <= 5
ORDER BY row_number;

DROP PROCEDURE IF EXISTS DisplayOneToFifty;

DELIMITER $$

CREATE PROCEDURE DisplayOneToFifty()
BEGIN
    DECLARE counter INT DEFAULT 1;

    DROP TEMPORARY TABLE IF EXISTS Numbers_1_To_50;
    CREATE TEMPORARY TABLE Numbers_1_To_50 (
        number_value INT NOT NULL
    );

    WHILE counter <= 50 DO
        INSERT INTO Numbers_1_To_50 (number_value)
        VALUES (counter);

        SET counter = counter + 1;
    END WHILE;

    SELECT number_value
    FROM Numbers_1_To_50
    ORDER BY number_value;
END$$

DELIMITER ;

-- Execute the procedure:
CALL DisplayOneToFifty();

DROP VIEW IF EXISTS Top_Rating_Areas;

CREATE VIEW Top_Rating_Areas AS
SELECT
    row_number,
    area,
    average_rating
FROM (
    SELECT
        Area AS area,
        AVG(Rating) AS average_rating,
        ROW_NUMBER() OVER (
            ORDER BY AVG(Rating) DESC, Area ASC
        ) AS row_number
    FROM Jomato
    GROUP BY Area
) AS ranked_areas
WHERE row_number <= 5;

SELECT *
FROM Top_Rating_Areas
ORDER BY row_number;

CREATE TABLE IF NOT EXISTS Jomato_Insert_Log (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    restaurant_name VARCHAR(255),
    message VARCHAR(500) NOT NULL,
    inserted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DROP TRIGGER IF EXISTS after_jomato_insert;

DELIMITER $$

CREATE TRIGGER after_jomato_insert
AFTER INSERT ON Jomato
FOR EACH ROW
BEGIN
    INSERT INTO Jomato_Insert_Log
        (restaurant_name, message)
    VALUES
        (
            NEW.RestaurantName,
            CONCAT('New restaurant record inserted: ', NEW.RestaurantName)
        );
END$$

DELIMITER ;

-- Use the real column list and valid values from the imported schema.
-- Example only:
-- INSERT INTO Jomato
-- (RestaurantName, RestaurantType, Cuisines, TableBooking, Rating, Area)
-- VALUES ('Sample Restaurant', 'Casual Dining', 'Cafe', 1, 4.2, 'Downtown');

SELECT *
FROM Jomato_Insert_Log
ORDER BY log_id DESC;
