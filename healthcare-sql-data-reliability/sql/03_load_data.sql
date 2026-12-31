-- 03 | Reload the bundled sample. Run the mysql client from the project folder.
-- LOCAL INFILE must be enabled on the client and accepted by the local server.
USE healthcare_reliability;

TRUNCATE TABLE raw_claims;
TRUNCATE TABLE raw_lab_results;
TRUNCATE TABLE raw_prescriptions;
TRUNCATE TABLE raw_diagnoses;
TRUNCATE TABLE raw_encounters;
TRUNCATE TABLE raw_providers;
TRUNCATE TABLE raw_patients;

LOAD DATA LOCAL INFILE 'healthcare-sql-data-reliability/dataset/patients.csv'
INTO TABLE raw_patients CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'healthcare-sql-data-reliability/dataset/providers.csv'
INTO TABLE raw_providers CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'healthcare-sql-data-reliability/dataset/encounters.csv'
INTO TABLE raw_encounters CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'healthcare-sql-data-reliability/dataset/diagnoses.csv'
INTO TABLE raw_diagnoses CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'healthcare-sql-data-reliability/dataset/prescriptions.csv'
INTO TABLE raw_prescriptions CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'healthcare-sql-data-reliability/dataset/lab_results.csv'
INTO TABLE raw_lab_results CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'healthcare-sql-data-reliability/dataset/claims.csv'
INTO TABLE raw_claims CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;
