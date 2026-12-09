# Redis : fiche de référence<a href="https://github.com/MiKL5/data-engineering"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/redis/redis-original.svg" alt="Redis" height="64" align="right"></a>

Redis (**RE**mote **DI**ctionary **S**erver) est un magasin (et une bdd) clé-valeur NoSQL open source, en mémoire. Il sert surtout de cache applicatif ou de base à réponse rapide. Il offre la réplication, le scripting Lua, plusieurs niveaux de persistance et la haute disponibilité.
-
## Est-ce un « magasin » ou une « base de données » ?
C'est les deux. « Data store » est le terme générique ; « base de données » en est une espèce.
* Celon IBM : une base de données est un dépôt numérique pour stocker, gérer et sécuriser des données organisées, conçue pour la capture automatisée, les requêtes rapides et le traitement transactionnel.
* Un SGBD maintient et interroge la base, assure l'intégrité, la concurrence d'accès et la reprise après panne.
* Celon la FAQ de Redis : c'est une base de données en mémoire, persistante sur disque ; le jeu de données ne peut pas dépasser la mémoire.
* Redis a commencé comme cache et est devenu une base principale ; beaucoup de fournisseurs ne le proposent toutefois que comme cache.

Critère | Redis | SGBD relationnel
---|---|---
Modèle | Clé-valeur & structures typées | Tables & relations
Stockage principal | RAM & persistance optionnelle | Disque & cache interne
Requêtes complexes | Limitées | Point fort
Latence | Sous la milliseconde | Plus élevée (E/S disque)
Usages | Cache, sessions & temps réel | Données relationnelles

## Types de données de Redis
* Strings, bitfields, bitmaps
* Arrays
* Index géospatiaux
* Hashes
* JSON
* Lists
* Types probabilistes : Bloom filter, Count-min sketch, Cuckoo filter, HyperLogLog, t-digest, Top-K
* Sets, sorted sets
* Streams (journal en ajout seul)
* Time series
* Vector sets
## Persistance
RDB (_Redis Database_) prend des instantanés à un instant précis (point-in-time snapshots) de tout le jeu de données, à intervalles définis. Par défaut, le résultat est un fichier binaire dump.rdb. On règle la fréquence avec une directive comme `save 60 1000` : un instantané toutes les 60 secondes si au moins 1000 clés ont changé.

AOF (_Append Only File_) journalise chaque opération d'écriture reçue par le serveur, e.g. un `SET`. Au redémarrage, Redis rejoue ces opérations pour reconstruire le jeu de données d'origine. On l'active avec `appendonly yes`.

Critère | RDB | AOF
---|---|---
Principe | Photographie périodique | Journal de chaque écriture
Perte possible après un arrêt brutal | Les dernières minutes, selon la fréquence des instantanés redis | Environ 1 seconde avec la politique par défaut everysec redis
Taille du fichier | Compact | Généralement plus volumineux redis 
Redémarrage avec gros volume | Plus rapide redis | Plus lent
Point fort | Sauvegardes et reprise après sinistre redis | Durabilité

Les deux peuvent être combinés. Ce n'est pas une sauvegarde externe.

## Réplication et haute disponibilité
* Réplication asynchrone leader-suiveur ; un maître peut avoir plusieurs réplicas.
* Usages : scalabilité des lectures, sécurité des données, haute disponibilité.
* Sentinel et Cluster ajoutent la couche de haute disponibilité.
* Persistance fortement recommandée sur le maître et les réplicas.
* Une perte d'écritures récentes reste possible lors d'un basculement (déduction du mode asynchrone).

<details>
<summary> Historique de licence</summary>

* Mars 2024 : BSD vers RSALv2/SSPLv1 (non reconnues OSI).
* Mai 2025 : Redis 8 ajoute l'AGPLv3 (approuvée OSI).
* Valkey, fork de Redis 7.2.4, reste sous BSD.
* L'AGPL impose d'ouvrir le code d'un service bâti dessus, sauf licence commerciale. Faites relire ce point par un juriste.

</details>

<details>
<summary>Offres managées</summary>

IBM Cloud Databases for Redis : compatible avec les API, formats et clients Redis ; sauvegardes, supervision et mise à l'échelle gérées. Redis est une marque déposée de Redis Ltd.

</details>

<details>
<summary>Vigilance (connaissances générales, à vérifier)</summary>

* Ne jamais exposer Redis sur Internet sans authentification, ACL et TLS.
* Dimensionner la RAM et définir une politique d'éviction (`maxmemory`).
* Données personnelles : minimisation, durée de conservation (TTL) et sécurité au sens du RGPD.

</details><br>

> Sources
> *  https://redis.io/docs/latest/develop/data-types/
> *  https://redis.io/docs/latest/operate/oss_and_stack/management/persistence/
> *  https://redis.io/docs/latest/operate/oss_and_stack/management/replication/
> *  https://redis.io/docs/latest/develop/get-started/faq/
> *  https://www.ibm.com/think/topics/redis
> *  https://www.ibm.com/think/topics/database
> *  https://lwn.net/Articles/1019686/