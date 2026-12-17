
from pathlib import Path
import os

from dotenv import load_dotenv
from sqlalchemy import URL, create_engine
from sqlalchemy.engine import Engine


# ==================================================
# 1. CONFIGURACIÓN GENERAL
# ==================================================

PROJECT_ROOT = Path(__file__).resolve().parents[1]

# Cargar variables de entorno
load_dotenv(PROJECT_ROOT / ".env")


# ==================================================
# 2. CREAR CONEXIÓN A POSTGRESQL
# ==================================================

def get_engine() -> Engine:
    """
    Crea y devuelve una conexión a PostgreSQL.
    Las credenciales se obtienen del archivo .env.
    """

    required_variables = [
        "POSTGRES_USER",
        "POSTGRES_PASSWORD",
        "POSTGRES_DB",
    ]

    missing_variables = [
        variable
        for variable in required_variables
        if not os.getenv(variable)
    ]

    if missing_variables:
        raise ValueError(
            "Faltan variables en el archivo .env: "
            + ", ".join(missing_variables)
        )

    database_url = URL.create(
        drivername="postgresql+psycopg",
        username=os.getenv("POSTGRES_USER"),
        password=os.getenv("POSTGRES_PASSWORD"),
        host=os.getenv("POSTGRES_HOST", "localhost"),
        port=int(os.getenv("POSTGRES_PORT", "5433")),
        database=os.getenv("POSTGRES_DB"),
    )

    engine = create_engine(
        database_url,
        pool_pre_ping=True,
        pool_recycle=1800,
    )

    return engine
