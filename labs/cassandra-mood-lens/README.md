# Atelier Cassandra — Cassandra Mood Lens<a href="https://github.com/MiKL5/data-engineering"><img src="https://upload.wikimedia.org/wikipedia/commons/5/5e/Cassandra_logo.svg" alt="Cassandra" height="64" align="right"></a>
<div align="center"><br>

![Apache Cassandra](https://img.shields.io/badge/Apache%20Cassandra-5.0-1287B1?logo=apachecassandra&logoColor=white) &nbsp; ![CQL](https://img.shields.io/badge/CQL-3-blue) &nbsp; ![cqlsh](https://img.shields.io/badge/cqlsh-shell-informational) &nbsp; ![Python](https://img.shields.io/badge/Python-3.14%2B-3776AB?logo=python&logoColor=white) &nbsp; ![Docker](https://img.shields.io/badge/Compose-2496ED?logo=docker&logoColor=white) &nbsp; ![RGPD](https://img.shields.io/badge/RGPD-privacy%20by%20design-green)

</div>

Initiation à **Apache Cassandra**. Journal d'humeur couplé à un catalogue de métadonnées photographiques (EXIF).
## Objectifs
1. Comprendre la modélisation **orientée requêtes** (clé de partition, clustering, dénormalisation).
2. Maîtriser TTL, batchs journalisés et requêtes préparées avec le pilote Python.
3. Appliquer le RGPD : pseudonymisation, minimisation, durée de conservation, effacement.
## Démarrer
```sh
cd labs/cassandra-mood-lens
python -m venv .venv && source .venv/bin/activate             # Pour éviter cqlsh
pip install -r requirements.txt
export PSEUDO_SALT="$(openssl rand -hex 16)"                  # sel secret, hors dépôt

docker compose up -d
docker compose ps                                             # attendre « healthy » (1 à 2 min)
docker compose exec -T cassandra cqlsh -f /cql/01_schema.cql
```
### Utiliser "`cqlsh`"
`cqlsh` est le shell CQL de Cassandra. Le conteneur doit juste être démarré et `healthy` (`docker compose ps`).
```sh
docker compose exec cassandra cqlsh
```
L'invite `cqlsh>` apparaît. Chaque instruction se termine par `;`. Pour quitter : `exit`.
```sql
USE atelier;
SELECT DISTINCT pseudo_id, jour FROM humeurs_par_jour LIMIT 5;
```
Besoin | Commande
---|---
Exécuter un fichier depuis PowerShell | `docker compose exec -T cassandra cqlsh -f /cql/01_schema.cql`
Exécuter un fichier depuis `cqlsh` | `SOURCE '/cql/02_queries.cql';`
Exécuter une seule instruction | `docker compose exec cassandra cqlsh -e "SELECT cluster_name FROM system.local;"`

Les commandes [sont expliquées ici](docs/commandes-cql/).
### Scripts CQL
Pour saisir le code cql saisir `docker compose exec cassandra cqlsh`.
Fichier | Rôle
---|---
`cql/01_schema.cql` | Keyspace et tables
`cql/02_queries.cql` | Requêtes de démonstration, à rejouer à la main (`SOURCE '/cql/02_queries.cql';` dans `cqlsh`)
`cql/99_teardown.cql` | `DROP KEYSPACE IF EXISTS atelier;`, à lancer explicitement
### Utiliser Python (éviter le cql)
```sh
python -m src.cli seed
python -m src.cli demo  --user alice --tag cactus
python -m src.cli erase --user alice
python -m pytest -q

# ou
python -m src.cli seed && python -m src.cli demo --user alice --tag cactus && python -m src.cli erase --user alice && python -m pytest -q
```

<details><summary>Avertissements et dépannage</summary>

* **Dev uniquement** : `SimpleStrategy` avec `replication_factor = 1` ; en production, `NetworkTopologyStrategy`.
* `DROP` conserve un instantané (`auto_snapshot: true` par défaut).  Pour effacer réelement, faire `docker compose down -v`.
* L'effacement crée des pierres tombales, supprimées après `gc_grace_seconds` (10 jours par défaut) et une compaction.
* `NoHostAvailable` : le conteneur n'est pas encore *healthy*.
* Sous Python 3.14+, utiliser `cassandra-driver>=3.29.2`. La compatibilité du pilote avec Cassandra 5.0.
* Pour repartir de zéro, faire `docker compose down -v`.

</details><br>

> ⚠️ Ldes données sont synthétiques.