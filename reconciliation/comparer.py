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
    ("Cle de doublon (Q07)",       "v_compte_cle",                        "intermediate.int_compte_cle",                        ["Id", "nom_norm"]),
    ("Paires d'exclusion (Q07)",   "(SELECT DISTINCT compte_a, compte_b, motif FROM calc_q07_exclusion)",
                                   "(SELECT DISTINCT compte_a, compte_b, motif FROM intermediate.int_q07_exclusion)", ["compte_a", "compte_b", "motif"]),
]

# Les 13 regles : lignes en anomalie, vue SQLite contre modele dbt
REGLES = [
    ("Q01", "v_q01_injoignables",                "marts.q01_injoignables",                ["Id"]),
    ("Q02", "v_q02_polices_sans_numero",         "marts.q02_polices_sans_numero",         ["Id"]),
    ("Q03", "v_q03_polices_sans_compte",         "marts.q03_polices_sans_compte",         ["Id"]),
    ("Q05", "v_q05_comptes_sans_statut",         "marts.q05_comptes_sans_statut",         ["Id"]),
    ("Q07", "v_q07_doublons_resume",             "marts.q07_doublons_resume",             ["Id", "niveau"]),
    ("Q08", "v_q08_polices_sans_statut",         "marts.q08_polices_sans_statut",         ["Id"]),
    ("Q09", "v_q09_polices_sans_compagnie",      "marts.q09_polices_sans_compagnie",      ["Id"]),
    ("Q11", "v_q11_entreprises_sans_contact",    "marts.q11_entreprises_sans_contact",    ["Id"]),
    ("Q12", "v_q12_comptes_sans_police",         "marts.q12_comptes_sans_police",         ["Id"]),
    ("Q14", "v_q14_dates_incoherentes",          "marts.q14_dates_incoherentes",          ["Id", "incoherence"]),
    ("Q16", "v_q16_taches_proprietaire_inactif", "marts.q16_taches_proprietaire_inactif", ["tache_id"]),
    ("Q17", "v_q17_statut_tache_desactive",      "marts.q17_statut_tache_desactive",      ["tache_id", "valeur_cible"]),
    ("Q18", "v_q18_clients_sans_echeance",       "marts.q18_clients_sans_echeance",       ["Id"]),
]


def cles(lignes):
    return {tuple(str(v) for v in l) for l in lignes}


def comparer_lignes(sqlite, duck, libelle, vue, modele, cle):
    """Compare comptage ET contenu. Renvoie True si identique."""
    colonnes = ", ".join(cle)
    a = cles(sqlite.execute(f"SELECT {colonnes} FROM {vue}").fetchall())
    b = cles(duck.execute(f"SELECT {colonnes} FROM {modele}").fetchall())
    n_sqlite = sqlite.execute(f"SELECT COUNT(*) FROM {vue}").fetchone()[0]
    n_dbt = duck.execute(f"SELECT COUNT(*) FROM {modele}").fetchone()[0]
    en_trop, manquants = b - a, a - b
    ok = n_sqlite == n_dbt and not en_trop and not manquants
    print(f"{libelle:<29}{n_sqlite:>8}{n_dbt:>8}  {len(en_trop):>8}{len(manquants):>10}  "
          f"{'IDENTIQUE' if ok else 'ECART'}")
    for nom, ens in (("en trop dans dbt", en_trop), ("absents de dbt", manquants)):
        for exemple in sorted(ens)[:3]:
            print(f"      exemple {nom} : {exemple}")
    return ok


def comparer_mesures(sqlite, duck):
    """Le tableau de bord : quality_checks.executer() (le VRAI script du portfolio)
    contre marts.mesure_qualite. Anomalies, population et verdict, regle par regle."""
    from quality_checks import executer   # importe depuis le portfolio (lecture seule)
    synthese, _ = executer(sqlite)
    orig = {r["Règle"]: (int(r["Anomalies"]), int(r["Population"]), r["Verdict"])
            for _, r in synthese.iterrows()}
    dbt = {r[0]: (r[1], r[2], r[3]) for r in duck.execute(
        "SELECT regle, anomalies, population, verdict FROM marts.mesure_qualite").fetchall()}
    print(f"\n{'Regle':<7}{'Anomalies SQLite / dbt':>24}{'Population SQLite / dbt':>26}  "
          f"{'Verdict SQLite / dbt':<22}")
    print("-" * 86)
    ecarts = 0
    for regle in sorted(set(orig) | set(dbt)):
        o, d = orig.get(regle), dbt.get(regle)
        ok = o == d
        ecarts += not ok
        fo = lambda x, i: "-" if x is None else str(x[i])  # noqa: E731
        print(f"{regle:<7}{fo(o,0):>12} /{fo(d,0):>9}{fo(o,1):>15} /{fo(d,1):>9}  "
              f"{fo(o,2):>8} /{fo(d,2):<8}  {'IDENTIQUE' if ok else 'ECART'}")
    return ecarts


def main():
    sqlite = construire()
    duck = duckdb.connect(str(chemin_duckdb()), read_only=True)

    print(f"\n{'Objet':<29}{'SQLite':>8}{'dbt':>8}  {'en trop':>8}{'manquants':>10}  Verdict")
    print("-" * 78)
    ecarts = 0
    print("Populations (intermediate)")
    for libelle, vue, modele, cle in PAIRES:
        ecarts += not comparer_lignes(sqlite, duck, libelle, vue, modele, cle)
    print("Lignes en anomalie (marts)")
    for regle, vue, modele, cle in REGLES:
        ecarts += not comparer_lignes(sqlite, duck, "  " + regle, vue, modele, cle)

    ecarts += comparer_mesures(sqlite, duck)

    sqlite.close()
    duck.close()
    print("-" * 86)
    print("Reconciliation OK : resultats identiques." if not ecarts
          else f"{ecarts} objet(s) en ecart : a expliquer avant d'aller plus loin.")
    return 1 if ecarts else 0


if __name__ == "__main__":
    sys.exit(main())
