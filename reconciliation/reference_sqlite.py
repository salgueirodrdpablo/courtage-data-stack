"""
reference_sqlite.py - Reconstruit le pipeline ORIGINAL (SQLite + vues SQL du portfolio)
sur exactement la meme base fictive que l'entrepot DuckDB.

Le portfolio est utilise en LECTURE SEULE : on importe son generateur, son
chargement (load.py) et ses fichiers de vues, mais la base SQLite est ecrite
dans CE projet (data/reference_sqlite.db). Rien n'est ecrit dans le portfolio.

La date de reference est lue dans raw._chargement : les deux pipelines
travaillent donc forcement sur la meme base, meme un autre jour.
"""
import sqlite3
import sys
from pathlib import Path

import duckdb

RACINE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(RACINE / "ingestion"))
from charger_raw import lire_env, trouver_portfolio  # noqa: E402

import os  # noqa: E402

FICHIERS_VUES = ["00_vues.sql", "02_doublons.sql", "03_vues_complement.sql"]


def chemin_duckdb():
    return RACINE / os.environ.get("DUCKDB_PATH", "data/entrepot.duckdb")


def date_reference():
    """La date avec laquelle la couche raw a ete generee."""
    con = duckdb.connect(str(chemin_duckdb()), read_only=True)
    ref = con.execute("SELECT max(date_reference) FROM raw._chargement").fetchone()[0]
    con.close()
    return ref


def construire(verbeux=True):
    """Genere la base fictive (meme date), la charge en SQLite, rejoue les vues.
    Renvoie une connexion SQLite ouverte."""
    lire_env()
    portfolio = trouver_portfolio()
    sys.path.insert(0, str(portfolio / "scripts"))
    from fictif.generer_extraction import generer  # noqa: E402
    from load import charger, creer_index           # noqa: E402

    ref = date_reference()
    chemin = RACINE / "data" / "reference_sqlite.db"
    chemin.unlink(missing_ok=True)
    conn = sqlite3.connect(chemin)
    charger(generer(ref=ref), conn)
    creer_index(conn)
    for nom in FICHIERS_VUES:
        conn.executescript((portfolio / "scripts" / "sql" / nom).read_text(encoding="utf-8"))
    conn.commit()
    if verbeux:
        print(f"Reference SQLite : {chemin}  (date de reference {ref})")
    return conn


if __name__ == "__main__":
    construire().close()
