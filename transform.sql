-- (Versión para MySQL)

USE f1_project;

DROP TABLE IF EXISTS fact_races;
DROP TABLE IF EXISTS dim_drivers;
DROP TABLE IF EXISTS dim_teams;
DROP TABLE IF EXISTS dim_circuits;

-- 1. CREACIÓN DE TABLAS 

-- Tabla de Dimensión para Pilotos
CREATE TABLE dim_drivers (
    driver_id INTEGER PRIMARY KEY AUTO_INCREMENT,
    driver_name VARCHAR(255) NOT NULL UNIQUE
);

-- Tabla de Dimensión para Equipos
CREATE TABLE dim_teams (
    team_id INTEGER PRIMARY KEY AUTO_INCREMENT,
    team_name VARCHAR(255) NOT NULL UNIQUE
);

-- Tabla de Dimensión para Circuitos
CREATE TABLE dim_circuits (
    circuit_id INTEGER PRIMARY KEY AUTO_INCREMENT,
    circuit_name VARCHAR(255) NOT NULL,
    grand_prix_name VARCHAR(255),
    continent VARCHAR(255)
);

-- Tabla de Hechos para las Carreras
CREATE TABLE fact_races (
    race_id INTEGER PRIMARY KEY AUTO_INCREMENT,
    race_date DATE,
    race_year INTEGER,
    circuit_id INTEGER,
    driver_id INTEGER,
    team_id INTEGER,
    race_time VARCHAR(255),
    laps REAL,
    FOREIGN KEY (circuit_id) REFERENCES dim_circuits(circuit_id),
    FOREIGN KEY (driver_id) REFERENCES dim_drivers(driver_id),
    FOREIGN KEY (team_id) REFERENCES dim_teams(team_id)
);


-- 2. INSERCIÓN Y TRANSFORMACIÓN DE DATOS

INSERT INTO dim_drivers (driver_name)
SELECT DISTINCT winner_name FROM raw_f1_winners;


INSERT INTO dim_teams (team_name)
SELECT DISTINCT team FROM raw_f1_winners;


INSERT INTO dim_circuits (circuit_name, grand_prix_name, continent)
SELECT DISTINCT circuit, grand_prix, continent FROM raw_f1_winners;


INSERT INTO fact_races (race_date, race_year, circuit_id, driver_id, team_id, race_time, laps)
SELECT
    raw.date,
    raw.year,
    cir.circuit_id,
    drv.driver_id,
    tm.team_id,
    raw.time,
    raw.laps
FROM
    raw_f1_winners AS raw
JOIN
    dim_circuits AS cir ON raw.circuit = cir.circuit_name AND raw.grand_prix = cir.grand_prix_name
JOIN
    dim_drivers AS drv ON raw.winner_name = drv.driver_name
JOIN
    dim_teams AS tm ON raw.team = tm.team_name;