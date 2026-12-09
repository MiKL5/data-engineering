<h1><b>Data Engineering</b><a href="https://github.com/MiKL5/"><img src="assets/iconDE.webp" alt="Data Engineering" align="right" height="64px"></a></h1>
<div align="center"><h3><i>Sans donnée fiable, il n'y a ni décision, ni modèle, ni produit.</i></h3>

Le **Data Engineering** est la discipline qui rend les données _exploitables_ avant même qu'on ne les interroge. Elle conçoit les infrastructures qui **collectent**, **transforment**, **stockent** et **acheminent** l'information. Les analystes, les data scientists et les applications y puisent ensuite sans friction.

Là où la Data Science cherche des réponses, le Data Engineering construit le terrain sur lequel elles deviennent possibles : des schémas rigoureux, des flux orchestrés, des bases performantes, une qualité mesurée et une conformité au **RGPD** pensée dès la conception.

<small>**Ingestion** · **Modélisation** · **Stockage** · **Orchestration** · **Qualité** · **Gouvernance**</small></div><br>

## **Gestion de Bases de Données**

<p align="center"><i>Choisir le bon moteur, c'est décider de ce que les données pourront faire.</i></p>

### Bases relationnelles
* <img src="https://upload.wikimedia.org/wikipedia/commons/2/29/Postgresql_elephant.svg" alt="PostgreSQL" height="20px"> [**PostgreSQL**](https://github.com/MiKL5/PostgreSQL) — La référence open source du relationnel-objet. Garanties **ACID**, modélisation rigoureuse, requêtes SQL avancées : intégrité d'abord, puissance ensuite.
* <img src="https://upload.wikimedia.org/wikipedia/commons/4/41/Microsoft_SQL_Server_2025_icon.svg" alt="SQL Server" height="20px"> [**SQL Server**](https://github.com/MiKL5/SQLserver) — Le SGBD de l'écosystème Microsoft. Administration, procédures stockées et **T-SQL** pour industrialiser la logique métier au plus près des données.
<!-- * <picture><source media="(prefers-color-scheme: dark)" srcset="https://mariadb.com/wp-content/uploads/2026/11/mariadb_logo_white_vertical_2026.png"><source media="(prefers-color-scheme: light)" srcset="https://mariadb.com/wp-content/uploads/2026/11/mariadb_logo_black_vertical_2026-1.png"><img src="https://mariadb.com/wp-content/uploads/2026/11/mariadb_logo_black_vertical_2026-1.png" alt="MariaDB" height="20"></picture> [**MariaDB**](https://github.com/MiKL5/afpaDev) — Le relationnel open source, fiable et transactionnel (**ACID**) : modélisation et requêtage SQL. -->
### Bases NoSQL<!-- & stockage en mémoire-->
* <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/mongodb/mongodb-original.svg" alt="MongoDB" height="20px"> [**MongoDB**](https://github.com/MiKL5/MongoDB) — Quand le schéma évolue plus vite que les migrations. Documents (modèle en JSON, stockage en BSON) flexibles et pipelines d'**agrégation** pour interroger des données hétérogènes.
* <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/redis/redis-original.svg" alt="Redis" height="20px"> [**Redis** (_en exploration_)](docs/redis) — La vitesse de la mémoire vive (*in-memory*). Cache, sessions et compteurs atomiques en clé-valeur, avec réponses en quelques millisecondes.
### Bases orientées graphe
* <img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/neo4j/neo4j-original.svg" alt="Neo4j" height="20px"> [**Neo4j**](https://github.com/MiKL5/data-engineering/tree/master/docs/neo4j) — Quand la valeur est dans les relations. Modélisation en **graphe de propriétés**, requêtes **Cypher**, contraintes d'unicité, import idempotent et audit d'intégrité.

<br><div align="center"><a href="#"><img src="assets/de.webp" alt="Data Engineering"></a></div><br><br>

## **Projets**
### Neo4j — Graphe de connaissances
* [**NeuroGraph**](https://github.com/MiKL5/neurograph) — Déploiement conteneurisé sous Docker (Neo4j Community), modélisation en graphe de propriétés avec contraintes `UNIQUE` et import idempotent (`MERGE`).
<!-- ### Redis — Stockage en mémoire & cache
* [**xxx**](projects/xxx) — Déploiement conteneurisé sous Docker (`redis:8-trixie`, persistance AOF), modélisation de clés hiérarchiques, gestion de l'expiration et inspection non bloquante. -->
<!-- ### Évolutions Big Data & Calcul Distribué (Feuille de route)
* **Apache Cassandra** — Base NoSQL distribuée à colonnes larges (haute disponibilité, modélisation orientée requêtes).
* **Apache Spark** — Moteur de calcul distribué en mémoire déployé sous Docker (traitement batch et connecteurs SGBD). -->

<hr><div align="center"><h3><b>Contenu connexe</b></h3><a href="https://github.com/MiKL5/business-intelligence">📊 Business Intelligence</a> &nbsp; · &nbsp; <a href="https://github.com/MiKL5/DS">🔬 Data Science</a> &nbsp; · &nbsp; <a href="https://github.com/MiKL5/artificial-intelligence/">🤖 Intelligence artificielle</a> &nbsp; · &nbsp; <a href="https://github.com/MiKL5/machine-learning">🧠 Machine Learning</a></div>