import argparse
from   datetime    import date
from   .privacy    import pseudonymiser
from   .repository import Repository, connecter
from   .seed       import peupler

def main() -> None:
    ap  = argparse.ArgumentParser(prog="atelier")
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("seed", help="insère des données synthétiques")
    d   = sub.add_parser("demo", help="exécute les requêtes de démonstration")
    d.add_argument("--user", default="alice")
    d.add_argument("--tag", default="cactus")
    e   = sub.add_parser("erase", help="droit à l'effacement")
    e.add_argument("--user", required=True)
    args = ap.parse_args()

    cluster, session = connecter()
    try:
        repo = Repository(session)
        if args.cmd == "seed":
            peupler(repo)
            print("Jeu de données synthétique inséré.")
        elif args.cmd == "demo":
            pid = pseudonymiser(args.user)
            print(f"Pseudo-identifiant : {pid}")
            print("Humeurs du jour :", repo.humeurs_du_jour(pid, date.today()))
            print("Valence moyenne (7 j) :", repo.valence_moyenne(pid))
            for p in repo.photos_recentes(pid, 3):
                print("Photo :", p.titre, p.pris_le, p.iso, list(p.tags))
            for p in repo.photos_par_tag(args.tag, 3):
                print(f"Tag #{args.tag} :", p.titre, p.pseudo_id[:8], "…")
        elif args.cmd == "erase":
            print(repo.effacer_utilisateur(pseudonymiser(args.user)))
    finally:
        cluster.shutdown()


if __name__ == "__main__":
    main()