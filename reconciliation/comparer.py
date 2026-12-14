"""
comparer.py - Reconciliation niveau 3 : pipeline ORIGINAL (SQLite) contre dbt (DuckDB).

Pour chaque paire (vue SQLite, modele dbt), on compare :
  - le nombre de lignes ;
  - les lignes elles-memes (cles presentes d'un cote et pas de l'autre).
Deux comptages egaux ne suffisent pas : 10 lignes en trop et 10 en moins
donnent le meme total. On compare donc aussi le CONTENU.

    python reconciliation/comparer.py          (depuis la racine du projet)

Code de sortie 1 si au moins un ecart : utilisable en CI ou par Dagster.
"""
import sys

import duckdb

from reference_sqlite import chemin_duckdb, construire

# (libelle, vue SQLite, modele dbt "schema.table", colonnes formant la cle)
PAIRES = [
    ("Comptes reels",              "v_compte_reel",                       "intermediate.int_compte_reel",                       ["Id"]),
    ("Perimetre de travail",       "v_compte_perimetre",                  "intermediate.int_compte_perimetre",                  ["Id"]),
    ("Perimetre du suivi (Q18)",   "v_compte_perimetre_suivi",            "intermediate.int_compte_perimetre_suivi",            ["Id"]),
    ("Perimetre hors negoc. (Q12)", "v_compte_perimetre_hors_negociation", "intermediate.int_compte_perimetre_hors_negociation", ["Id"]),
    ("Polices evaluees",           "v_police_evaluee",                    "intermediate.int_police_evaluee",                    ["Id"]),
    ("Taches ouvertes",            "v_tache_ouverte",                     "intermediate.int_tache_ouverte",                     ["Id"]),
    ("Echeance -> compte",         "v_q18_echeance_compte",               "intermediate.int_echeance_compte",                   ["TaskId", "AccountId", "via"]),
    ("Comptes lies",               "v_comptes_lies",                      "intermediate.int_comptes_lies",                      ["compte_a", "compte_b"]),
]


def cles(lignes):
    return {tuple(str(v) for v in l) for l in lignes}


def main():
    sqlite = construire()
    duck = duckdb.connect(str(chemin_duckdb()), read_only=True)

    print(f"\n{'Objet':<29}{'SQLite':>8}{'dbt':>8}  {'en trop':>8}{'manquants':>10}  Verdict")
    print("-" * 78)
    ecarts = 0
    for libelle, vue, modele, cle in PAIRES:
        colonnes = ", ".join(cle)
        a = cles(sqlite.execute(f"SELECT {colonnes} FROM {vue}").fetchall())
        b = cles(duck.execute(f"SELECT {colonnes} FROM {modele}").fetchall())
        n_sqlite = sqlite.execute(f"SELECT COUNT(*) FROM {vue}").fetchone()[0]
        n_dbt = duck.execute(f"SELECT COUNT(*) FROM {modele}").fetchone()[0]
        en_trop, manquants = b - a, a - b
        ok = n_sqlite == n_dbt and not en_trop and not manquants
        ecarts += not ok
        print(f"{libelle:<29}{n_sqlite:>8}{n_dbt:>8}  {len(en_trop):>8}{len(manquants):>10}  "
              f"{'IDENTIQUE' if ok else 'ECART'}")
        for nom, ens in (("en trop dans dbt", en_trop), ("absents de dbt", manquants)):
            for exemple in sorted(ens)[:3]:
                print(f"      exemple {nom} : {exemple}")

    sqlite.close()
    duck.close()
    print("-" * 78)
    print("Reconciliation OK : resultats identiques." if not ecarts
          else f"{ecarts} objet(s) en ecart : a expliquer avant d'aller plus loin.")
    return 1 if ecarts else 0


if __name__ == "__main__":
    sys.exit(main())
