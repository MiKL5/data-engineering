# ChronoCache — Notes d'expérimentation
## 1. Contexte de l'environnement
* **Service :** `redis` (conteneur `chronocache-redis`, image `redis:8-trixie`)
* **Réseau :** `127.0.0.1:6379:6379`
* **Persistance :** `--appendonly yes` avec volume `redis_data`
## 2. Observations CLI
* **Ping :** `PING` -> `PONG`
* **Cache (`cache:cours:101`) :** `SET ... EX 60`, observation de `TTL` jusqu'à `-2` (clé absente -> rechargement depuis la base principale et réhydratation du cache)
* **Session (`session:user:0001`) :** `HSET`, modification ciblée de `dernier_cours` vers `"102"`, `HGETALL`, `EXPIRE ... 1800`
* **Compteur (`stats:vues:cours:101`) :** `INCR` puis `INCRBY ... 5` -> cumul atomique (`6`)
* **Inspection & nettoyage :** `SCAN 0 MATCH cache:* COUNT 10`, `TYPE session:user:0001` (`hash`), `DEL cache:cours:101` (`0` si déjà expirée)
## 3. Points de vigilance & débogage
* `docker compose exec` utilise le nom du service (`redis`), pas le `container_name`.
* Privilégier `SCAN` plutôt que `KEYS` pour ne pas bloquer l'instance.
* Ne pas utiliser Redis seul comme stockage critique sans source de vérité persistante.