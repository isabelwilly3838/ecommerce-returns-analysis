-- Runs once, the first time the MySQL container starts (see docker-compose.yml).
-- Loads the 10 distribution centres so Denodo can read them over JDBC.

USE returns_dc;

CREATE TABLE distribution_centers (
  id   INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- BigQuery's CSV export has a header row and quotes names that contain commas (e.g. "Memphis, TN").
LOAD DATA INFILE '/tmp/distribution_centers.csv'   -- cleaned copy made by 00_normalise_csv.sh
INTO TABLE distribution_centers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id, name);

