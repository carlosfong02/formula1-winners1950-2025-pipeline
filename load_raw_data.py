import os
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv

# Carga las variables del archivo .env
load_dotenv()

# --- Configuración del Proyecto (leída desde .env) ---
CSV_FILE = 'winners_f1_1950_2025_v2.csv'
DB_NAME = os.getenv("DB_NAME")
TABLE_NAME = 'raw_f1_winners'
DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_HOST = os.getenv("DB_HOST")
DB_PORT = os.getenv("DB_PORT")

def load_csv_to_mysql():
    # ... (El resto de la función se queda exactamente igual)
    try:
        print(f"Leyendo datos desde {CSV_FILE}...")
        df = pd.read_csv(CSV_FILE)
        print("Lectura de datos completada.")

        connection_string = f'mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}'
        engine = create_engine(connection_string)

        print(f"Cargando datos en la tabla '{TABLE_NAME}'...")
        df.to_sql(TABLE_NAME, engine, if_exists='replace', index=False)

        print("¡Carga de datos completada con éxito a través de Python!")

    except FileNotFoundError:
        print(f"Error: No se encontró el archivo {CSV_FILE}.")
    except Exception as e:
        print(f"Ocurrió un error inesperado: {e}")

if __name__ == "__main__":
    load_csv_to_mysql()