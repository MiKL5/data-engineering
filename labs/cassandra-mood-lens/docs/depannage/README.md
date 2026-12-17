# Dépannage — erreurs rencontrées dans le lab
Chaque entrée donne le symptôme, la cause et la correction. Les commandes `docker compose …` et `python …` se tapent dans **PowerShell** ou **bash** ; le CQL se tape dans `cqlsh` (invite `cqlsh>`).

Symptôme | Cause | Correction
---|---|---
`pytest -q` : `ModuleNotFoundError: src` | `pytest` seul n'ajoute pas le dossier du projet au chemin d'import | Utiliser `python -m pytest -q`
`cassandra.DependencyException: Unable to load a default connection class` | Le pilote utilise `asyncore`, absent de Python 3.14 | `python -m pip install pyasyncore` (ligne `pyasyncore; python_version >= "3.14"` dans `requirements.txt`)
`No keyspace has been specified` | Aucun keyspace sélectionné dans `cqlsh` | `USE atelier;` ou préfixer `atelier.table`
Prompt `...` qui ne revient pas | Instruction sans `;` final | Ctrl+C puis retaper avec `;` |
`(0 rows)` avec `'<PSEUDO_ID>'` | Le texte du modèle n'a pas été remplacé | Prendre une vraie valeur avec `SELECT DISTINCT pseudo_id, jour FROM humeurs_par_jour LIMIT 5;`
`Aggregation query used without partition key` | `COUNT(*)` sans `WHERE` | Avertissement sans gravité sur un lab
## Ordre de démarrage
```powershell
docker compose up -d
docker compose ps          # attendre (healthy)
docker compose exec -T cassandra cqlsh -f /cql/01_schema.cql
docker compose exec -T cassandra cqlsh -f /cql/03_seed.cql
```
## Persistance des données
`docker compose down` supprime le conteneur ; sans volume nommé dans `docker-compose.yml`, les données sont perdues. Pour conserver la base entre deux sessions, utiliser `docker compose stop` puis `docker compose start`.
## Idempotence
`03_seed.cql` utilise des clés fixes : le relancer écrase les mêmes lignes. Le `seed` Python génère de nouveaux UUID de photos à chaque exécution : le relancer ajoute des doublons dans `photos_par_utilisateur` et `photos_par_tag`.