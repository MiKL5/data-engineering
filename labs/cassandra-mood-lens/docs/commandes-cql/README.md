# Commandes CQL du projet — référence détaillée<a href="../../"><img src="https://upload.wikimedia.org/wikipedia/commons/5/5e/Cassandra_logo.svg" alt="Cassandra" height="64" align="right"></a>
Ce document recense toutes les commandes utilisées dans `cassandra-mood-lens`, classées par famille. Il distingue trois niveaux :

Niveau | Où on le tape | Exemples
---|---|---
**CQL** | `cqlsh` ou pilote Python | `SELECT`, `INSERT`, `DROP`
**Commandes cqlsh** | uniquement dans `cqlsh` (pas depuis un pilote) | `SOURCE`, `TRACING`, `DESCRIBE`
**nodetool** | terminal du conteneur (ce n'est pas du CQL) | `flush`, `compact`, `tablestats`

Chaque instruction CQL se termine par `;`.
## 1. Accéder à "`cqlsh`"
```powershell
docker compose exec cassandra cqlsh                                               # shell interactif
docker compose exec -T cassandra cqlsh -f /cql/01_schema.cql                      # exécuter un fichier
docker compose exec cassandra cqlsh -e "SELECT cluster_name FROM system.local;"   # une instruction
```
Élément | Explication
---|---
`docker compose exec` | Exécute une commande dans le conteneur prêt
`-T` | Désactive l'allocation d'un terminal (indispensable en mode non interactif)
`-f <fichier>` | Exécute le fichier CQL puis quitte
`-e "<instruction>"` | Exécute une seule instruction puis quitte
`/cql/...` | Chemin **dans le conteneur** : le dossier `./cql` y est monté en lecture seule

Dans le shell interactif : `exit` pour quitter, `SOURCE '/cql/02_queries.cql';` pour exécuter un fichier.
## 2. DDL : définir le schéma
### 2.1 `CREATE KEYSPACE`
```sql
CREATE KEYSPACE IF NOT EXISTS atelier
    WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};
```
* **Keyspace** : conteneur de tables ; il porte les options communes, dont la réplication.
* `IF NOT EXISTS` : pas d'erreur si le keyspace existe déjà (script rejouable).
* `SimpleStrategy` + `replication_factor: 1` : une seule copie des données. En **développement uniquement** ; en production on utilise `NetworkTopologyStrategy`.
### 2.2 `USE`
```sql
USE atelier;
```
Fixe le keyspace courant : on peut alors écrire `humeurs_par_jour` au lieu de `atelier.humeurs_par_jour`. Commande propre à cqlsh.
### 2.3 `CREATE TABLE` : humeurs
```sql
CREATE TABLE IF NOT EXISTS humeurs_par_jour (
    pseudo_id  text,
    jour       date,
    horodatage timestamp,
    valence    int,
    emotion    text,
    note       text,
    PRIMARY KEY ((pseudo_id, jour), horodatage)
) WITH CLUSTERING ORDER BY (horodatage DESC)
    AND default_time_to_live = 31536000;
```

Élément | Explication
---|---
Types `text`, `date`, `timestamp`, `int` | Types CQL ; les colonnes sont **typées** et déclarées dans le schéma
`PRIMARY KEY ((pseudo_id, jour), horodatage)` | Les **doubles parenthèses** définissent une clé de partition **composite** `(pseudo_id, jour)` ; `horodatage` est la **clé de clustering**
Clé de partition | Détermine le nœud qui stocke la ligne ; toute requête performante la fournit en égalité
Clé de clustering | Trie les lignes à l'intérieur d'une partition |
`CLUSTERING ORDER BY (horodatage DESC)` | Les plus récentes en premier, sans `ORDER BY` à chaque lecture
`default_time_to_live = 31536000` | TTL par défaut en secondes (365 jours) : à expiration, la donnée est considérée supprimée (limitation de la conservation, RGPD art. 5.1.e)
### 2.4 `CREATE TABLE` : jours actifs (index manuel)
```sql
CREATE TABLE IF NOT EXISTS jours_actifs (
    pseudo_id text,
    jour      date,
    PRIMARY KEY ((pseudo_id), jour)
) WITH CLUSTERING ORDER BY (jour DESC)
    AND default_time_to_live = 31536000;
```
Cassandra ne peut pas supprimer une partition dont on ignore la clé. Cette table liste donc les jours écrits par un utilisateur, ce qui permet l'effacement.
### 2.5 `CREATE TABLE` : photos
```sql
CREATE TABLE IF NOT EXISTS photos_par_utilisateur (
    pseudo_id  text,
    pris_le    timestamp,
    photo_id   uuid,
    titre      text,
    iso        int,
    ouverture  float,
    focale_mm  int,
    tags       set<text>,
    PRIMARY KEY ((pseudo_id), pris_le, photo_id)
) WITH CLUSTERING ORDER BY (pris_le DESC, photo_id ASC);
```
* `uuid` : identifiant unique universel.
* `set<text>` : collection d'éléments uniques, sans ordre garanti d'insertion.
* Deux clés de clustering : `pris_le` (tri décroissant) puis `photo_id` pour départager deux photos prises à la même seconde.
### 2.6 `CREATE TABLE` : photos par tag (dénormalisation)
```sql
CREATE TABLE IF NOT EXISTS photos_par_tag (
    tag       text,
    pris_le   timestamp,
    photo_id  uuid,
    pseudo_id text,
    titre     text,
    PRIMARY KEY ((tag), pris_le, photo_id)
) WITH CLUSTERING ORDER BY (pris_le DESC, photo_id ASC);
```
CQL n'a pas de jointure : pour répondre à « quelles photos portent ce tag ? », on **duplique** volontairement les données dans une table dont la clé de partition est le tag. C'est le principe de la modélisation orientée requêtes.
## 3. DML : écrire et lire
### 3.1 `SELECT DISTINCT` : découvrir des partitions (Q0)
```sql
SELECT DISTINCT pseudo_id, jour FROM humeurs_par_jour LIMIT 5;
```
* `DISTINCT` n'est permis que sur les colonnes de la clé de partition.
* Sans `WHERE`, la requête parcourt toutes les partitions : acceptable en développement, à éviter en production.
* `LIMIT 5` borne le nombre de résultats.
### 3.2 `SELECT` sur une partition (Q1)
```sql
SELECT horodatage, valence, emotion
FROM   humeurs_par_jour
WHERE  pseudo_id = '<PSEUDO_ID>' AND jour = '2026-12-16';
```
* Le `WHERE` fournit **toute** la clé de partition en égalité : Cassandra va directement au bon nœud.
* Remplacer `<PSEUDO_ID>` par une valeur réelle (voir Q0), sinon le résultat est vide.
* Le résultat est trié selon l'ordre de clustering (récent d'abord).
### 3.3 `TTL()` : durée de conservation restante (Q1 bis)
```sql
SELECT horodatage, TTL(valence) AS secondes_restantes
FROM humeurs_par_jour
WHERE pseudo_id = '<PSEUDO_ID>' AND jour = '2026-12-16'
LIMIT 3;
```
`TTL(colonne)` renvoie le nombre de secondes avant expiration de la valeur ; `AS` donne un alias à la colonne de résultat.
### 3.4 `SELECT` sur la table des photos (Q2)
```sql
SELECT pris_le, titre, iso, ouverture, focale_mm, tags
FROM photos_par_utilisateur
WHERE pseudo_id = '<PSEUDO_ID>'
LIMIT 5;
```
Clé de partition seule en égalité : toutes les photos de l'utilisateur, les plus récentes d'abord.
### 3.5 `SELECT` par tag (Q3)

```sql
SELECT pris_le, titre, pseudo_id
FROM photos_par_tag
WHERE tag = 'cactus'
LIMIT 5;
```
Lecture dans la table dénormalisée : une seule partition, celle du tag.
### 3.6 Contre-exemple : `ALLOW FILTERING`
```sql
SELECT * FROM humeurs_par_jour WHERE emotion = 'anxiété';
```
Cette requête est **refusée** : aucune clé de partition n'est fournie et `emotion` n'a pas d'index. Cassandra n'autorise pas par défaut les requêtes qui balayent toutes les partitions. Ajouter `ALLOW FILTERING` force le balayage, avec une performance imprévisible. Un index SAI (Cassandra 5.0) permettrait d'interroger cette colonne sans `ALLOW FILTERING`.
### 3.7 `INSERT` (démonstration de pierre tombale)
```sql
INSERT INTO atelier.humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note)
VALUES ('demo', '2026-12-17', '2026-12-17 10:00:00+0000', 1, 'test', '');
```
En CQL, `INSERT` est un **upsert** : s'il existe déjà une ligne avec la même clé primaire, elle est écrasée. La clause `VALUES` suit l'ordre des colonnes nommées.
### 3.8 `SELECT COUNT(*)` et `GROUP BY` : compter
```sql
SELECT COUNT(*) FROM humeurs_par_jour;
SELECT pseudo_id, COUNT(*) FROM photos_par_utilisateur GROUP BY pseudo_id;
SELECT pseudo_id, jour, COUNT(*) FROM humeurs_par_jour GROUP BY pseudo_id, jour;
```
* `COUNT(*)` sans `WHERE` parcourt toutes les partitions : cqlsh affiche `Aggregation query used without partition key`. Acceptable sur un lab, à éviter en production.
* `GROUP BY` n'est possible que sur les colonnes de la clé de partition (puis de clustering, dans l'ordre). Ici : `pseudo_id` pour les photos, `(pseudo_id, jour)` pour les humeurs.
### 3.9 `BEGIN BATCH … APPLY BATCH` : écrire dans plusieurs tables
```sql
BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note)
    VALUES ('demo', '2026-12-16', '2026-12-16 08:30:00+0000', 2, 'sérénité', 'Matin calme');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo', '2026-12-16');
APPLY BATCH;
```
Un batch journalisé garantit que toutes les écritures finiront par être appliquées, ou aucune. Il sert ici à garder les tables dénormalisées cohérentes, pas à aller plus vite. Pour une photo, on fixe l'`uuid` à la main (ex. `11111111-1111-1111-1111-111111111111`) afin qu'il soit identique dans `photos_par_utilisateur` et dans chaque ligne de `photos_par_tag`.
### 3.10 `COPY FROM` : charger un CSV (commande cqlsh)
```sql
COPY atelier.humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note)
FROM '/cql/humeurs.csv' WITH HEADER = true;
```
Le chemin est celui **du conteneur**. `COPY` n'écrit que dans la table nommée : il ne met pas à jour les tables dénormalisées ni `jours_actifs`.
### 3.11 Les fichiers `.cql` du dossier `cql/`
Fichier | Rôle
---|---
`01_schema.cql` | Crée le keyspace et les tables (`CREATE`)
`02_queries.cql` | Lit les données (`SELECT`, requêtes Q0 à Q3)
`03_seed.cql` | Remplit une base de démonstration, de façon idempotente (`BEGIN BATCH … APPLY BATCH`)
`10_teardown.cql` | Supprime le keyspace (`DROP KEYSPACE`)

Ordre habituel : `01_schema` → `03_seed` (ou `seed` Python) → `02_queries` → `10_teardown`. Le jeu `03_seed.cql` utilise les pseudonymes `demo_alice`, `demo_bastien`, `demo_chloe` : il coexiste avec les données du `seed` Python sans les écraser.
## 4. Suppression : DELETE, TRUNCATE, DROP
Commande | Portée | Pierres tombales
---|---|---
`DELETE` | lignes, colonnes ou partitions | Oui
`TRUNCATE TABLE` | toutes les données d'une table (la table reste) | Non
`DROP TABLE` | la table et ses données | Non
`DROP KEYSPACE` | le keyspace, ses tables et leurs données | Non
### 4.1 `DELETE`
```sql
-- une ligne précise
DELETE FROM atelier.humeurs_par_jour
WHERE pseudo_id = 'demo' AND jour = '2026-12-17' AND horodatage = '2026-12-17 10:00:00+0000';

-- toute une partition
DELETE FROM atelier.humeurs_par_jour WHERE pseudo_id = '<PSEUDO_ID>' AND jour = '2026-12-16';
```
Cassandra traite une suppression comme une **écriture** : elle insère un marqueur horodaté, la **pierre tombale** (*tombstone*). Elle est conservée `gc_grace_seconds` (10 jours par défaut) avant d'être supprimée lors d'une compaction.
### 4.2 `TRUNCATE`
```sql
TRUNCATE TABLE atelier.humeurs_par_jour;
```
Vide la table sans la supprimer, sans pierres tombales. Par défaut (`auto_snapshot: true`), un instantané est créé avant : les données restent sur disque jusqu'à `nodetool clearsnapshot`.
### 4.3 `DROP`
```sql
DROP TABLE IF EXISTS atelier.photos_par_tag;
DROP KEYSPACE IF EXISTS atelier;
```
Suppression **immédiate et irréversible** (sauf instantané automatique). `IF EXISTS` évite l'erreur si l'objet est absent. Le fichier `cql/10_teardown.cql` contient `DROP KEYSPACE IF EXISTS atelier;`.
## 5. Observer : TRACING, DESCRIBE
### 5.1 `TRACING`
```sql
TRACING ON;
SELECT * FROM atelier.humeurs_par_jour WHERE pseudo_id = 'demo' AND jour = '2026-12-17';
TRACING OFF;
```
Commande cqlsh : affiche les étapes du traitement de chaque requête. Lignes utiles :

Ligne de la trace | Signification
---|---
`Executing single-partition query on ...` | La requête cible une seule partition (bon signe)
`Skipped N/M non-slice-intersecting sstables, included K due to tombstones` | SSTables ignorées / retenues à cause de pierres tombales
`Read X live rows and Y tombstone cells` | Lignes vivantes lues et pierres tombales rencontrées
### 5.2 `DESCRIBE`
```sql
DESCRIBE KEYSPACES;
```
Liste les keyspaces. C'est la commande du *healthcheck* de `docker-compose.yml` : le conteneur est « healthy » quand `cqlsh` y répond.
## 6. Maintenance : ALTER et nodetool
### 6.1 `ALTER TABLE` : `gc_grace_seconds`
```sql
ALTER TABLE atelier.humeurs_par_jour WITH gc_grace_seconds = 0;     -- dev, nœud unique
ALTER TABLE atelier.humeurs_par_jour WITH gc_grace_seconds = 864000; -- valeur par défaut (10 jours)
```
`gc_grace_seconds` est l'âge minimal d'une pierre tombale avant purge. À 0, c'est acceptable uniquement sur un **nœud unique** : sur un cluster, un nœud resté hors ligne plus longtemps que ce délai peut faire réapparaître des données supprimées.
### 6.2 `nodetool` (hors CQL)
```sh
docker compose exec cassandra nodetool flush atelier
docker compose exec cassandra nodetool compact atelier humeurs_par_jour
docker compose exec cassandra nodetool garbagecollect atelier humeurs_par_jour
docker compose exec cassandra nodetool tablestats atelier.humeurs_par_jour
docker compose exec cassandra nodetool clearsnapshot --all
```
Commande | Effet
---|---
`flush` | Écrit la memtable (mémoire) sur disque en SSTable
`compact` | Force la compaction de toutes les SSTables (beaucoup d'espace disque requis)
`garbagecollect` | Supprime les pierres tombales éligibles par petites compactions (moins d'espace disque, plus de CPU)
`tablestats` | Statistiques par table, dont « Average/Maximum tombstones per slice »
`clearsnapshot --all` | Supprime tous les instantanés (dont ceux créés par `TRUNCATE` et `DROP`)

Compter les pierres tombales d'une SSTable (si l'outil est présent dans l'image) :
```sh
docker compose exec cassandra bash -c "sstablemetadata /var/lib/cassandra/data/atelier/humeurs_par_jour-*/*-Data.db | grep -i droppable"
```
La ligne « Estimated droppable tombstones » donne le rapport entre pierres tombales et colonnes.
## 7. CQL généré par le code Python
Le fichier `src/repository.py` envoie ces instructions via des **requêtes préparées** (`?` = paramètre lié) : l'analyse du texte se fait une seule fois côté serveur et l'injection CQL est impossible.
```sql
INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES (?, ?, ?, ?, ?, ?);
INSERT INTO jours_actifs (pseudo_id, jour) VALUES (?, ?);
SELECT horodatage, valence, emotion, note FROM humeurs_par_jour WHERE pseudo_id = ? AND jour = ?;
SELECT jour FROM jours_actifs WHERE pseudo_id = ?;
DELETE FROM humeurs_par_jour WHERE pseudo_id = ? AND jour = ?;
DELETE FROM jours_actifs WHERE pseudo_id = ?;
INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES (?, ?, ?, ?, ?, ?, ?, ?);
INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES (?, ?, ?, ?, ?);
SELECT pris_le, photo_id, titre, iso, ouverture, focale_mm, tags FROM photos_par_utilisateur WHERE pseudo_id = ? LIMIT ?;
SELECT pris_le, photo_id, pseudo_id, titre FROM photos_par_tag WHERE tag = ? LIMIT ?;
DELETE FROM photos_par_utilisateur WHERE pseudo_id = ?;
DELETE FROM photos_par_tag WHERE tag = ? AND pris_le = ? AND photo_id = ?;
```
Deux écritures sont regroupées dans un **batch journalisé** (`BatchType.LOGGED`) :
* humeur + jour actif ;
* photo + une ligne par tag.
Un batch journalisé garantit que toutes les écritures finiront par être appliquées ou aucune, y compris entre plusieurs tables. Ce n'est **pas** un outil d'optimisation, et il n'offre pas d'isolation transactionnelle entre partitions.

La fonction `effacer_utilisateur()` illustre le droit à l'effacement (RGPD art. 17) : lecture des jours actifs, suppression de chaque partition d'humeurs, suppression de l'index, puis suppression des lignes de `photos_par_tag` et de la partition de `photos_par_utilisateur`. Ces suppressions créent des pierres tombales : l'effacement physique n'est complet qu'après `gc_grace_seconds` et une compaction.
## Sources
* [Data Definition (CQL) — Apache Cassandra](https://cassandra.apache.org/doc/latest/cassandra/developing/cql/ddl.html)
* [Data Manipulation (CQL) — Apache Cassandra](https://cassandra.apache.org/doc/latest/cassandra/developing/cql/dml.html)
* [Tombstones — Apache Cassandra](https://cassandra.apache.org/doc/latest/cassandra/managing/operating/compaction/tombstones.html)
* [Inserting and querying — Apache Cassandra](https://cassandra.apache.org/doc/latest/cassandra/getting-started/querying.html)
* [sstablemetadata — Apache Cassandra](https://cassandra.apache.org/doc/4.0/cassandra/tools/sstable/sstablemetadata.html)