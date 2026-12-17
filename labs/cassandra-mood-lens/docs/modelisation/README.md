# Modélisation Cassandra<a href="../../"><img src="https://upload.wikimedia.org/wikipedia/commons/5/5e/Cassandra_logo.svg" alt="Cassandra" height="64" align="right"></a>
## Principe cardinal
En relationnel on modélise les *entités*, puis on écrit les requêtes.  
Avec Cassandra on **liste d'abord les requêtes**, puis on crée une table par requête.
## Partition key vs clustering key
* Partition key &nbsp; &nbsp;: détermine le nœud qui stocke la donnée (répartition).
* Clustering key : trie les lignes à l'intérieur de la partition.
## Décisions
1. `humeurs_par_jour` : la partition composite (pseudo_id, jour) borne la taille
   d'une partition. Une clé (pseudo_id) seule croîtrait indéfiniment.
2. `photos_par_tag` &nbsp; &nbsp; : duplication volontaire (dénormalisation). Le stockage est
   peu coûteux, les lectures multi-partitions le sont.
3. `jours_actifs` &nbsp; &nbsp; &nbsp; &nbsp; : table d'index manuelle, requise pour l'effacement.
4. Batch LOGGED &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; : garantit l'atomicité entre tables, mais coûte en performance.
   Ce n'est pas un outil d'optimisation.
## Limites connues<!--  (exercices proposés) -->
* `photos_par_tag` &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; : partition potentiellement non bornée → ajouter un bucket mensuel `(tag, mois)`.
* Effacement = tombstones : comprendre `gc_grace_seconds` et la réparation.
* RF=1 : aucune tolérance de panne. Essayer un cluster à 3 nœuds.
* Interdit en pratique &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; : `ALLOW FILTERING`, scans complets.