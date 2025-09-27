# Pipeline de Datos y Análisis Histórico de la F1 con SQL

![Python](https://img.shields.io/badge/python-3.12-blue.svg)
![MySQL](https://img.shields.io/badge/mysql-%2300f.svg?style=for-the-badge&logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/sql-%23FFD700.svg?style=for-the-badge&logo=sql&logoColor=black)

## Descripción del Proyecto
Este proyecto implementa un pipeline de datos **ELT (Extract, Load, Transform)** para procesar y analizar más de 70 años de historia de la Fórmula 1. Los datos crudos, obtenidos de un dataset de Kaggle, se cargan en un servidor **MySQL**. Posteriormente, se utiliza **SQL puro** para realizar la transformación, limpieza y modelado de los datos, creando un esquema relacional limpio con tablas de hechos y dimensiones.

Finalmente, se ejecutan consultas SQL avanzadas para extraer insights y responder preguntas complejas sobre la historia de este deporte.

## Flujo del Proyecto (ELT)
El pipeline sigue un enfoque "SQL-First", donde la transformación principal ocurre directamente en la base de datos:
`[Archivo CSV]` -> `[Python Script (Load)]` -> `[MySQL (Tabla Raw)]` -> `[transform.sql (SQL)]` -> `[Modelo Limpio (Tablas Dim/Fact)]` -> `[analysis.sql (SQL Avanzado)]` -> `[Insights]`

## Características Clave
* **Pipeline ELT**: Carga de datos crudos y transformación posterior directamente en la base de datos.
* **Modelado de Datos Relacional**: Creación de un esquema simple con tablas de hechos (`fact_races`) y dimensiones (`dim_drivers`, `dim_teams`, `dim_circuits`).
* **Transformación con SQL**: Uso de SQL para la limpieza, normalización y estructuración de los datos.
* **Análisis Avanzado con SQL**: Consultas complejas utilizando **CTEs** y **Funciones de Ventana** para generar insights profundos.
* **Manejo Seguro de Credenciales**: Uso de variables de entorno (`.env`) para proteger la información de conexión a la base de datos.

## Tecnologías Utilizadas
* **Lenguajes:** Python, SQL
* **Base de Datos:** MySQL
* **Librerías Python:** Pandas, SQLAlchemy, PyMySQL
* **Herramientas:** Git/GitHub, PopSQL / MySQL Workbench

## Configuración e Instalación
1.  **Clonar el repositorio:**
    ```bash
    git clone [https://github.com/carlosfong02/formula1-winners1950-2025-pipeline.git](https://github.com/carlosfong02/formula1-winners1950-2025-pipeline.git)
    cd formula1-winners1950-2025-pipeline
    ```
2.  **Instalar dependencias de Python:**
    ```bash
    pip install -r requirements.txt
    ```
3.  **Configurar la Base de Datos:**
    * Asegúrate de tener un servidor MySQL local corriendo.
    * Crea una base de datos: `CREATE DATABASE f1_project;`
4.  **Configurar Variables de Entorno:**
    * Crea un archivo `.env` en la raíz del proyecto y añade tus credenciales de MySQL:
    ```
    DB_USER="root"
    DB_PASSWORD="TU_CONTRASEÑA"
    DB_NAME="f1_project"
    DB_HOST="localhost"
    DB_PORT="3306"
    ```

## Uso del Pipeline
1.  **Cargar los Datos Crudos**: Ejecuta el script de Python para cargar el CSV en MySQL.
    ```bash
    python load_raw_data.py
    ```
2.  **Transformar los Datos**: Ejecuta el contenido del archivo `transform.sql` en tu cliente SQL preferido para crear y poblar el modelo de datos limpio.

3.  **Realizar el Análisis**: Ejecuta las consultas del archivo `analysis.sql` para obtener los insights.

## Ejemplo de Análisis Realizado
Una de las consultas avanzadas permite identificar qué equipo dominó cada década de la F1:

**Consulta:**
```sql
WITH TeamWinsByDecade AS (
    SELECT
        FLOOR(race_year / 10) * 10 AS decade,
        t.team_name,
        COUNT(r.race_id) AS wins_in_decade
    FROM fact_races AS r
    JOIN dim_teams AS t ON r.team_id = t.team_id
    GROUP BY decade, t.team_name
),
RankedTeams AS (
    SELECT
        decade,
        team_name,
        wins_in_decade,
        ROW_NUMBER() OVER(PARTITION BY decade ORDER BY wins_in_decade DESC) as team_rank
    FROM TeamWinsByDecade
)
SELECT
    CONCAT(decade, 's') AS decade,
    team_name,
    wins_in_decade
FROM RankedTeams
WHERE team_rank = 1
ORDER BY decade;
```
**Resultado:**
| decade | team_name            | wins_in_decade |
| :---  | :---                  | :--- |
| 1950s | Ferrari               | 25 |
| 1960s | Lotus-Climax          | 24 |
| 1970s | Ferrari               | 37 |
| 1980s | McLaren-Honda         | 39 |
| 1990s | Williams-Renault      | 61 |
| 2000s | Ferrari               | 71 |
| 2010s | Mercedes              | 102 |
| 2020s | Red Bull Racing-Honda | 46 |
