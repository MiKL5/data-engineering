# Apache Cassandra — fiche de référence<a href="https://github.com/MiKL5/data-engineering"><img src="https://upload.wikimedia.org/wikipedia/commons/5/5e/Cassandra_logo.svg" alt="Cassandra" height="64" align="right"></a>
## 1. Définition
Apache Cassandra est une base de données **NoSQL distribuée** et libre. Elle implémente un modèle de stockage **à colonnes larges partitionné**, avec une **cohérence à terme** (*eventual consistency*). Conçue chez Facebook, elle combine les techniques de distribution et de réplication de **Dynamo** (Amazon) avec le modèle de données et le moteur de stockage de **Bigtable** (Google).

« NoSQL » (*not only SQL*) désigne une famille de conceptions de bases de données qui ne reposent pas sur des tables relationnelles : c'est un critère de **modèle de données et d'architecture**, pas de syntaxe. CQL ressemble à SQL, mais Cassandra n'est pas une base relationnelle.
## 2. Modèle de données
Terme | Définition
---|---
Keyspace | Conteneur de tables ; définit la stratégie de réplication
Table | Lignes et colonnes **typées** (schéma déclaré ; ajout de colonnes sans interruption)
Partition | Partie obligatoire de la clé primaire : identifie le nœud qui stocke la ligne
Row | Ensemble de colonnes identifié par la clé primaire (clé de partition + clés de clustering éventuelles)
Column | Une donnée typée appartenant à une ligne

* Toutes les requêtes performantes fournissent la **clé de partition**.
* Dans le fichier de données, les partitions sont triées par **jeton** (hachage de la clé de partition), et les lignes d'une partition suivent l'ordre des **clés de clustering**.
## 3. Architecture distribuée
### Anneau et partitionnement
* Hachage cohérent : chaque nœud possède un ou plusieurs **jetons** sur un anneau. La clé de partition est hachée, puis l'anneau est parcouru jusqu'à trouver autant de nœuds distincts que le facteur de réplication (RF).
* Quand le nombre de nœuds change, seule une petite fraction des clés migre.
* **Nœuds virtuels (vnodes)** : plusieurs jetons par nœud physique, pour équilibrer la charge.
### Réplication
* Chaque keyspace a sa stratégie. **`NetworkTopologyStrategy`** est requise en production ; **`SimpleStrategy`** ne convient qu'aux tests.
* Réplication **multi-maîtres** : tout réplica peut accepter une écriture.
* Appartenance au cluster et détection de pannes : protocole **gossip**.
### Cohérence
* Chaque opération choisit un **niveau de cohérence**. C'est la version Cassandra de la règle de Dynamo `R + W > N` (lecteurs + écrivains > réplicas).
* Résolution des conflits : **dernière écriture gagnante** (*last-write-wins*). Chaque mutation, suppressions comprises, est horodatée, et chaque colonne de chaque ligne a son propre horodatage. La justesse dépend donc des horloges (NTP requis).
* Convergence des réplicas : réparation à la lecture et *hinted handoff* (au mieux), puis **réparation anti-entropie** (arbres de Merkle), qui garantit la cohérence à terme.
### Théorème CAP et garanties
Cassandra choisit **disponibilité** et **tolérance au partitionnement**, en sacrifiant une part de cohérence. Garanties documentées :
* forte scalabilité, haute disponibilité, durabilité ;
* cohérence à terme des écritures sur une table ;
* **transactions légères** (LWT) linéarisables, via Paxos ;
* lots (*batches*) sur plusieurs tables : tout réussit à terme, ou rien.

**Non pris en charge** (choix délibéré) : transactions entre partitions, jointures distribuées, clés étrangères et intégrité référentielle.
## 4. Écriture, stockage et suppression
Le moteur est un arbre **LSM** (*Log Structured Merge*), optimisé pour l'écriture.

1. Journalisation dans le **commit log**.
2. Écriture dans la **memtable** (mémoire).
3. **Flush** de la memtable.
4. Stockage dans des **SSTables** immuables.

* Le commit log permet de rejouer les écritures après un arrêt brutal. Par défaut (`commitlog_sync: periodic`, 10 000 ms), jusqu'à cette durée de données peut être perdue en cas d'arrêt brutal.
* Une partition est en général répartie sur plusieurs SSTables ; la **compaction** les fusionne en arrière-plan (amplification d'écriture).
* Les **filtres de Bloom** accélèrent les lectures.

<details><summary>Suppressions, TTL et pierres tombales</summary>

* Une suppression écrit une **pierre tombale** (*tombstone*), conservée `gc_grace_seconds` (864 000 s, soit dix jours, par défaut) avant d'être supprimée lors d'une compaction.
* Une donnée avec **TTL** reçoit à expiration une pierre tombale, traitée comme les autres.
* Conséquence RGPD : l'effacement est **progressif**, pas instantané.
* `auto_snapshot` vaut `true` par défaut : un `DROP` ou un `TRUNCATE` conserve un instantané des données. Il ne s'efface pas seul (`auto_snapshot_ttl` n'est pas défini par défaut ; `nodetool clearsnapshot` les supprime).

</details>

## 5. CQL
CQL est un langage « SQL-like » pour définir le schéma et accéder aux données.

**Fonctions** : collections (set, map, list), types définis par l'utilisateur, tuples, fonctions et agrégats, index SAI, index secondaires locaux, LWT sur une partition, vues matérialisées (expérimentales).

**Règles de requête** :
* sur la clé de partition, seule l'égalité est permise (`IN` compte comme une égalité) ;
* la clé de partition est précisée avant les colonnes de clustering ;
* par défaut, aucune requête ne balaie toutes les partitions ; `ALLOW FILTERING` force ce balayage, avec une performance imprévisible ;
* avec un index **SAI** (Cassandra 5.0), une colonne hors clé peut être interrogée sans `ALLOW FILTERING`.
## 6. Application : `cassandra-mood-lens`
Table | Question | Choix
---|---|---
`humeurs_par_jour` | Humeurs de X le jour J | partition `(pseudo_id, jour)` ; TTL 365 j
`jours_actifs` | Quels jours X a-t-il écrit ? | table d'index manuelle pour l'effacement
`photos_par_utilisateur` | Dernières photos de X | clustering `pris_le DESC`
`photos_par_tag` | Photos d'un tag | duplication volontaire (pas de jointure)
## Sources
* [Overview — Apache Cassandra Documentation](https://cassandra.apache.org/doc/latest/cassandra/architecture/overview.html)
* [Dynamo — Apache Cassandra Documentation](https://cassandra.apache.org/doc/latest/cassandra/architecture/dynamo.html)
* [Guarantees — Apache Cassandra Documentation](https://cassandra.apache.org/doc/latest/cassandra/architecture/guarantees.html)
* [Storage Engine — Apache Cassandra Documentation](https://cassandra.apache.org/doc/latest/cassandra/architecture/storage-engine.html)
* [Data Manipulation (CQL) — Apache Cassandra Documentation](https://cassandra.apache.org/doc/latest/cassandra/developing/cql/dml.html)
* [Tombstones — Apache Cassandra Documentation](https://cassandra.apache.org/doc/latest/cassandra/managing/operating/compaction/tombstones.html)
* [cassandra.yaml — Apache Cassandra Documentation](https://cassandra.apache.org/doc/latest/cassandra/managing/configuration/cass_yaml_file.html)
* [Working with SAI — Apache Cassandra Documentation](https://cassandra.apache.org/doc/stable/cassandra/developing/cql/indexing/sai/sai-working-with.html)
* [What is a NoSQL database? — IBM](https://www.ibm.com/think/topics/nosql-databases)