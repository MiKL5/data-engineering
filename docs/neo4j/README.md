# Neo4j<a href="https://github.com/MiKL5/data-engineering"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/neo4j/neo4j-original.svg" alt="Neo4j" height="64" align="right"></a>

Neo4j est un SGBD NoSQL **orienté graphe**, stockant les données en **nœuds**, **relations** et **propriétés** plutôt que de tables ou de documents. Il suit le modèle du **graphe de propriétés**, garantit des transactions **ACID** et s'interroge avec le langage déclaratif **Cypher**. Il sert surtout quand la valeur est dans les connexions entre les données : réseaux, hiérarchies profondes, recommandations, graphes de connaissances.
-
## Qu'est-ce qu'un graphe de propriétés ?
Trois briques suffisent.
* **Nœud** ➜ une entité. Il porte aucun ou plusieurs **labels** (e.g. `Region`) et des **propriétés** en clé-valeur (e.g. `name`).
* **Relation** ➜ une connexion nommée entre deux nœuds. Elle a toujours un nœud de départ, un nœud d'arrivée, **un seul type** et une **direction**. Elle peut porter des propriétés, comme un nœud.
* **Propriété** ➜ une paire clé-valeur attachée à un nœud ou à une relation.

Critère | Neo4j | SGBD relationnel
---|---|---
Modèle | Nœuds, relations & propriétés | Tables & clés étrangères
Relations | Stockées nativement avec les données | Reconstruites par des `JOIN`
Schéma | Flexible, contraintes optionnelles | Fixe, imposé d'avance
Requêtes sur les liens profonds | Point fort | Coûteuses (`JOIN` en cascade)
Agrégations tabulaires massives | Moins adapté | Point fort
Usages | Réseaux, recommandation, graphe de connaissances | Données transactionnelles tabulaires

## Cypher
Cypher est le langage déclaratif de Neo4j, créé en 2011. Comme SQL, il décrit *ce que l'on cherche*, pas *comment le trouver*. Sa syntaxe dessine le motif recherché : `(nœud)-[:RELATION]->(autreNœud)`.
```cypher
MATCH (r:Region)-[:SUPPORTS]->(:Function {name: 'Régulation émotionnelle'})
RETURN DISTINCT r.name;
```
Deux versions coexistent depuis Neo4j 2025.06 : **Cypher 5** (figé : corrections et performances seulement) et **Cypher 25** (qui reçoit les nouveautés). Depuis Neo4j 2026.02, le `neo4j.conf` fourni définit Cypher 25 par défaut pour les nouvelles bases. On choisit la version par instance, par base ou par requête (`CYPHER 5` / `CYPHER 25` en préfixe).
## Index et contraintes
* **Contraintes** ➜ unicité, existence de propriété, type de propriété, clé de nœud et de relation. Elles rendent les données cohérentes et fiables.
* **Index** ➜ label natif, composite, texte intégral (nœuds et relations), **vectoriel**.
* Une contrainte d'unicité sur `name` empêche les doublons. Elle rend aussi un import avec `MERGE` rejouable sans effet de bord (idempotent).
## Éditions
Critère | Community (CE) | Enterprise (EE)
---|---|---
Licence | Open source GPLv3 | Édition commerciale
Déploiement | Instance unique | Instance unique ou **cluster**
Transactions ACID, Cypher, API | Oui | Oui
Bases multiples (hors `system` et base par défaut) | Non | Oui
Sauvegarde | Hors ligne (dump) | En ligne et différentielle
Cluster, bascule automatique | Non | Oui
Contrôle d'accès par rôles, LDAP | Non | Oui

Infinigraph est une édition Enterprise spécialisée (sharding horizontal automatique, Graph Data Science), sur abonnement séparé. **Aura** est le service managé dans le cloud et suit toujours la dernière version du serveur.
## Versions
Depuis janvier 2025, le serveur suit une **numérotation calendaire** `AAAA.MM.patch` (ex. 2026.10.2) au lieu de `majeure.mineure.patch`. Une version sort environ chaque mois, et certaines sont désignées **LTS** (support long). La dernière publiée est **2026.10.2** (6 novembre 2026), et la branche **5.26** est la dernière LTS de l'ancienne numérotation. Les mises à jour en ligne depuis 5.26 vers n'importe quelle version 2025-2026 sont prises en charge.
## Persistance et transactions
Neo4j journalise **chaque écriture** dans des fichiers de **journal de transactions** : données, index et contraintes. Ce journal garantit la cohérence, permet la reprise après incident et sert aux sauvegardes différentielles et au cluster.

Paramètre | Valeur par défaut
---|---
Emplacement | `<NEO4J_HOME>/data/transactions/<base>`
Rotation (`db.tx_log.rotation.size`) | 256 MiB
Rétention (`db.tx_log.rotation.retention_policy`) | `2 days 2G`
Point de reprise | `CALL db.checkpoint()` force un checkpoint

Ne supprimez jamais ces fichiers à la main : ce n'est pas pris en charge. Le journal reste un mécanisme de reprise, pas une sauvegarde externe.
## Cluster et haute disponibilité (Enterprise)
* Chaque base est répliquée entre des **primaires** (écritures et lectures, tolérance aux pannes) et des **secondaires** (lectures, réplication asynchrone).
* Les écritures passent par un **leader** et sont répliquées de façon synchrone vers les suiveurs (protocole **Raft**) avant validation.
* Si le leader ne répond plus, les suiveurs déclenchent une élection.
* Les secondaires peuvent avoir un léger retard : un *bookmark* garantit qu'un client lit ses propres écritures.

<details><summary>Offres managées</summary>

Neo4j Aura (AuraDB) est le service géré par Neo4j. Neo4j, Cypher, Bloom et Aura sont des marques déposées de Neo4j, Inc.

</details><details><summary>Vigilance</summary>

* Ne jamais exposer Neo4j (ports 7474 et 7687) sur Internet sans authentification et TLS.
* Utiliser un secret pour le mot de passe et épingler la version de l'image (pas de tag `latest`).
* Données personnelles : minimisation, durée de conservation et sécurité au sens du RGPD.
* Une relation du graphe est une affirmation : documenter sa provenance avant de la diffuser.

</details><br>

> Sources  
> [Neo4j Getting Started : What is a graph database](https://neo4j.com/docs/getting-started/get-started-with-neo4j/graph-database/)  
> [Neo4j Operations Manual : Introduction](https://neo4j.com/docs/operations-manual/current/introduction/)  
> [Neo4j Operations Manual : Transaction logging](https://neo4j.com/docs/operations-manual/current/database-internals/transaction-logs/)  
> [Neo4j Cypher Manual : Overview](https://neo4j.com/docs/cypher-manual/current/introduction/cypher-overview/)  
> [Neo4j Upgrade and Migration Guide : Introduction](https://neo4j.com/docs/upgrade-migration-guide/current/)  
> [Neo4j : Release Notes Archive](https://neo4j.com/release-notes/)