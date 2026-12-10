"""
charger_raw.py - Couche RAW (bronze) : base fictive -> DuckDB.

Reutilise SANS LE MODIFIER le generateur du portfolio courtage-qualite-donnees
(scripts/fictif/generer_extraction.py) et ecrit ses 15 objets tels quels
dans le schema `raw` de DuckDB, TOUTES LES COLONNES EN TEXTE (VARCHAR).
Le typage (dates, booleens, nombres) est le role de dbt (staging) : le schema
raw ne depend ainsi jamais des donnees du jour (une colonne vide aujourd'hui
et remplie demain garde le meme type).

    python ingestion/charger_raw.py

Configuration (fichier .env ou variables d'environnement) :
    PORTFOLIO_SOURCE  dossier du portfolio (detection automatique si absent)
    DUCKDB_PATH       base DuckDB (defaut : data/entrepot.duckdb)
    DATE_REFERENCE    AAAA-MM-JJ, date "du jour" des donnees (defaut : aujourd'hui)

Idempotent : chaque execution remplace les tables raw.
"""
import os
import sys
import time
from datetime import date, datetime
from pathlib import Path

import duckdb

RACINE = Path(__file__).resolve().parents[1]
GENERATEUR = Path("scripts") / "fictif" / "generer_extraction.py"


def lire_env(fichier=RACINE / ".env"):
    """Charge .env sans dependance externe ; une vraie variable d'environnement a priorite."""
    if not fichier.exists():
        return
    for ligne in fichier.read_text(encoding="utf-8-sig").splitlines():
        ligne = ligne.strip()
        if not ligne or ligne.startswith("#") or "=" not in ligne:
            continue
        cle, valeur = ligne.split("=", 1)
        os.environ.setdefault(cle.strip(), valeur.strip().strip('"'))


def trouver_portfolio():
    """Le dossier qui contient scripts/fictif/generer_extraction.py (gere le dossier en double)."""
    candidats = []
    if os.environ.get("PORTFOLIO_SOURCE"):
        candidats.append(Path(os.environ["PORTFOLIO_SOURCE"]))
    voisin = RACINE.parent / "stage_data_portfolio" / "courtage-qualite-donnees"
    candidats += [voisin, voisin / "courtage-qualite-donnees"]
    for base in candidats:
        for dossier in (base, base / base.name):
            if (dossier / GENERATEUR).exists():
                return dossier.resolve()
    sys.exit("Portfolio introuvable. Renseigner PORTFOLIO_SOURCE dans .env. Essaye : "
             + ", ".join(str(c) for c in candidats))


def main():
    lire_env()
    portfolio = trouver_portfolio()
    ref_txt = os.environ.get("DATE_REFERENCE", "").strip()
    ref = datetime.strptime(ref_txt, "%Y-%m-%d").date() if ref_txt else date.today()
    chemin_db = RACINE / os.environ.get("DUCKDB_PATH", "data/entrepot.duckdb")
    chemin_db.parent.mkdir(parents=True, exist_ok=True)

    print(f"Portfolio source : {portfolio}")
    print(f"Date de reference: {ref}")
    print(f"Entrepot DuckDB  : {chemin_db}\n")

    sys.path.insert(0, str(portfolio / "scripts"))   # comme run_pipeline.py
    from fictif.generer_extraction import generer    # noqa: E402

    t0 = time.perf_counter()
    donnees = generer(ref=ref)

    con = duckdb.connect(str(chemin_db))
    con.execute("CREATE SCHEMA IF NOT EXISTS raw")
    con.execute("""CREATE OR REPLACE TABLE raw._chargement (
                       objet VARCHAR, lignes INTEGER, colonnes INTEGER,
                       date_reference DATE, charge_le TIMESTAMP)""")
    charge_le = datetime.now()
    for objet, df in donnees.items():
        table = objet.lower()
        con.register("df_source", df)
        # COLUMNS(*)::VARCHAR : chaque colonne convertie en texte, noms conserves
        con.execute(f"CREATE OR REPLACE TABLE raw.{table} AS "
                    "SELECT COLUMNS(*)::VARCHAR FROM df_source")
        con.unregister("df_source")
        n = con.execute(f"SELECT count(*) FROM raw.{table}").fetchone()[0]
        con.execute("INSERT INTO raw._chargement VALUES (?, ?, ?, ?, ?)",
                    [objet, n, df.shape[1], ref, charge_le])
        statut = "OK" if n == len(df) else "ECART"
        print(f"  raw.{table:<26} {n:>7} lignes  {df.shape[1]:>3} colonnes  {statut}")
    con.close()
    print(f"\n{len(donnees)} objets charges en {time.perf_counter() - t0:.1f} s")


if __name__ == "__main__":
    main()
