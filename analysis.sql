-- 1. Primera y Última Victoria de Pilotos

SELECT
    d.driver_name,
    MIN(r.race_date) AS first_win,
    MAX(r.race_date) AS last_win
FROM
    fact_races AS r
JOIN
    dim_drivers AS d ON r.driver_id = d.driver_id
GROUP BY
    d.driver_name
HAVING
    COUNT(r.race_id) > 15
ORDER BY
    last_win DESC;

-- 2. Equipos con Mayor Variedad de Pilotos Ganadores

SELECT
    t.team_name,
    COUNT(DISTINCT r.driver_id) AS different_winning_drivers
FROM
    fact_races AS r
JOIN
    dim_teams AS t ON r.team_id = t.team_id
GROUP BY
    t.team_name
ORDER BY
    different_winning_drivers DESC
LIMIT 10;

-- 3. El Dúo Piloto-Equipo Más Exitoso

SELECT
    d.driver_name,
    t.team_name,
    COUNT(r.race_id) AS total_wins_together
FROM
    fact_races AS r
JOIN
    dim_drivers AS d ON r.driver_id = d.driver_id
JOIN
    dim_teams AS t ON r.team_id = t.team_id
GROUP BY
    d.driver_name,
    t.team_name
ORDER BY
    total_wins_together DESC
LIMIT 10;

-- 4. Análisis de Dominancia por Continente

WITH WinsByContinent AS (
    SELECT
        c.continent,
        d.driver_name,
        t.team_name,
        COUNT(r.race_id) AS wins,
        ROW_NUMBER() OVER(PARTITION BY c.continent ORDER BY COUNT(r.race_id) DESC) as rank_in_continent
    FROM
        fact_races AS r
    JOIN
        dim_circuits AS c ON r.circuit_id = c.circuit_id
    JOIN
        dim_drivers AS d ON r.driver_id = d.driver_id
    JOIN
        dim_teams AS t ON r.team_id = t.team_id
    GROUP BY
        c.continent,
        d.driver_name,
        t.team_name
)
SELECT
    continent,
    driver_name,
    team_name,
    wins
FROM
    WinsByContinent
WHERE
    rank_in_continent <= 3
ORDER BY
    continent,
    wins DESC;