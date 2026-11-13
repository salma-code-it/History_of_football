from pathlib import Path
import duckdb

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data" / "raw"
DB_PATH = BASE_DIR / "projet_BI" / "dev.duckdb"

# Connexion à la base persistante
con = duckdb.connect(str(DB_PATH))

files = {
    "results": "results.csv",
    "shootouts": "shootouts.csv",
    "goalscorers": "goalscorers.csv",
    "former_names": "former_names.csv",
    "ranking_fifa_historical": "ranking_fifa_historical.csv",
    "world_cups": "WorldCups.csv",
}

# Fichiers lus entièrement en texte : DuckDB ne devine aucun type.
# Pour WorldCups, la colonne Attendance contient des points comme séparateurs
# de milliers (ex. 1.045.246) : le nettoyage se fait dans stg_world_cups.
ALL_VARCHAR = {"world_cups"}

for table_name, filename in files.items():
    csv_path = DATA_DIR / filename

    if not csv_path.exists():
        raise FileNotFoundError(f"Fichier introuvable : {csv_path}")

    options = ", all_varchar = true" if table_name in ALL_VARCHAR else ""

    # Charger les données brutes sans supprimer de lignes
    csv_path_sql = str(csv_path).replace("\\", "/")
    con.execute(
        f"""
        CREATE OR REPLACE TABLE raw_{table_name} AS
        SELECT *
        FROM read_csv_auto('{csv_path_sql}', header = true{options})
        """
    )

    count = con.execute(f"SELECT COUNT(*) FROM raw_{table_name}").fetchone()[0]

    print(f"Table raw_{table_name} : {count} lignes")


print("\nTables chargées avec succès :")
print(con.execute("SHOW TABLES").fetchall())

con.close()