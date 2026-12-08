# Journal de session CLI — ChronoCache (Redis 8)<a href="../"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/redis/redis-original.svg" alt="Redis" height="64" align="right"></a>

Ce journal est la trace commentée de mes manipulations de `redis-cli` et **Docker**, ainsi que les points de diagnostic relevés durant l'exécution.

> **Note de nettoyage :** Par rapport à la sortie brute du terminal, les erreurs de saisie purement accidentelles ont été retirées (`HGETALL` sans clé, noms de modèles `cache:cours:{id}` saisis comme commandes, et `docker compose down` exécuté dans le prompt `redis-cli` au lieu du shell hôte). En revanche, les observations techniques réelles (distinction service/conteneur et comportement post-expiration) sont conservées ci-dessous.
___
## 1. Démarrage et connexion au service Docker

```powershell
# Démarrage en arrière-plan et contrôle d'état
docker compose up -d
docker compose ps
# NAME                IMAGE            COMMAND                  SERVICE   CREATED         STATUS                   PORTS
# chronocache-redis   redis:8-trixie   "docker-entrypoint.s…"   redis     4 minutes ago   Up 4 minutes (healthy)   127.0.0.1:6379->6379/tcp

# Tentative avec le nom de conteneur (échec attendu avec docker compose exec)
docker compose exec -it chronocache-redis redis-cli
# service "chronocache-redis" is not running

# Connexion réussie avec le nom de service déclaré dans compose.yml
docker compose exec -it redis redis-cli
```
* **Diagnostic retenu :** `docker compose exec` cible le **nom du service** (`redis`) défini dans `compose.yml`, et non le `container_name` (`chronocache-redis`).


## 2. Diagnostic de connectivité et cycle de vie du cache (`String` + `TTL`)

```text
127.0.0.1:6379> ping
PONG

127.0.0.1:6379> SET cache:cours:101 '{"titre": "Introduction au SQL", "niveau": "Debutant"}' EX 60
OK

127.0.0.1:6379> GET cache:cours:101
"{\"titre\": \"Introduction au SQL\", \"niveau\": \"Debutant\"}"

127.0.0.1:6379> TTL cache:cours:101
(integer) 32

# Après expiration des 60 secondes :
127.0.0.1:6379> GET cache:cours:101
(nil)

127.0.0.1:6379> TTL cache:cours:101
(integer) -2
```

* **Observations :**
  * Tant que la clé est active, `TTL` décrémente chaque seconde (`32` s restantes ici).
  * Une fois le délai écoulé, `GET` renvoie `(nil)` et `TTL` retourne `(integer) -2` (clé absente). Côté application, ce *cache miss* impose de relire la donnée depuis la base relationnelle principale et de réhydrater le cache.

## 3. Gestion d'une session utilisateur (`Hash` + `EXPIRE`)

```text
127.0.0.1:6379> HSET session:user:0001 nom "Gemini" role "etudiant" dernier_cours "101"
(integer) 3

127.0.0.1:6379> HGETALL session:user:0001
1) "nom"
2) "Gemini"
3) "role"
4) "etudiant"
5) "dernier_cours"
6) "101"

# Mise à jour ciblée d'un champ existant (retourne 0 car aucun nouveau champ n'est créé)
127.0.0.1:6379> HSET session:user:0001 dernier_cours "102"
(integer) 0

127.0.0.1:6379> EXPIRE session:user:0001 1800
(integer) 1

127.0.0.1:6379> HGETALL session:user:0001
1) "nom"
2) "Gemini"
3) "role"
4) "etudiant"
5) "dernier_cours"
6) "102"
```

* **Observation :** Le `Hash` permet de modifier uniquement `dernier_cours` sans réécrire l'intégralité de l'objet, puis d'appliquer une expiration glissante de `1800` secondes (30 minutes).

## 4. Compteur atomique (`INCR` / `INCRBY`) et inspection (`SCAN`, `TYPE`, `DEL`)

```text
127.0.0.1:6379> INCR stats:vues:cours:101
(integer) 1

127.0.0.1:6379> INCRBY stats:vues:cours:101 5
(integer) 6

127.0.0.1:6379> GET stats:vues:cours:101
"6"

127.0.0.1:6379> SCAN 0 MATCH cache:* COUNT 10
1) "0"
2) (empty array)

127.0.0.1:6379> TYPE session:user:0001
hash

127.0.0.1:6379> DEL cache:cours:101
(integer) 0
```

* **Observations :**
  * `INCR` et `INCRBY` garantissent une incrémentation atomique sans perte lors d'accès concurrents.
  * `SCAN 0 MATCH cache:* COUNT 10` retourne un curseur à `"0"` et un tableau vide car la clé `cache:cours:101` avait déjà expiré (`TTL` à `-2`) — ce qui explique également pourquoi `DEL cache:cours:101` renvoie `(integer) 0` (aucune clé supprimée).
  * En production, `SCAN` est systématiquement privilégié par rapport à `KEYS` afin de parcourir l'espace de clés par lots sans bloquer l'instance.

## 5. Clôture de la session

```text
# Quitter le client interactif redis-cli
127.0.0.1:6379> exit
```

```powershell
# Arrêter proprement le conteneur depuis PowerShell (le volume redis_data est conservé)
docker compose down
```