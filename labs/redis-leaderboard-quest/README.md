# redis-leaderboard-quest (Quête du classement)<a href="https://github.com/MiKL5/data-engineering"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/redis/redis-original.svg" alt="Redis" height="64" align="right"></a>
<div align="center">

![Redis](https://img.shields.io/badge/Redis-DC382D?style=flat&logo=redis&logoColor=white) &nbsp; ![Compose](https://img.shields.io/badge/Docker%20Compose-2496ED?style=flat&logo=docker&logoColor=white)

</div>

> Créez un classement de jeu avec les **ensembles triés Redis**.
## Objectifs
* Lancer Redis (`redis:8-trixie`) dans un conteneur Docker avec Docker Compose.
* Utiliser `redis-cli` pour manipuler des chaînes, des compteurs, des Sorted Sets et des TTL.
* Comprendre la persistance (AOF + volume).
## Prérequis
* Docker Desktop ou Docker Engine (`docker --version`)
* Un terminal
## Démarrer
```bash
docker compose up -d
docker compose ps
docker exec -it redis-leaderboard-quest redis-cli
```
Pour être sûr que redis-cli est prêt, tapez `PING`, il répond `PONG`.  
## Exécuter les commandes
Les commandes sont dans ['cmd-redis-cli.txt'](cmd-redit-cli.txt).
## Concepts
Concept | Signification
---|---
Base en mémoire | Les données vivent en RAM : très rapide, volatile sans persistance.
Clé-valeur | Chaque valeur se retrouve grâce à une clé unique.
Sorted Set | Membres uniques, chacun avec un score ; toujours triés par score.
`ZADD` | `Z` = sorted set, `ADD` = ajouter ; syntaxe `ZADD clé score membre`.
TTL / `EX` | *Time-to-live* : la clé est supprimée après N secondes.
AOF | *Append Only File* : chaque écriture est journalisée puis rejouée au redémarrage.
Volume Docker | Stockage géré par Docker qui survit au conteneur.
Port `127.0.0.1:6379:6379` | Expose le port uniquement à la machine.
Opération atomique | `INCR` s'exécute sans interférence d'un autre client.
## Nettoyage
```bash
docker compose down      # conserve les données
docker compose down -v   # supprime aussi le volume
```