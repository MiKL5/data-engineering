-- Destruire complètementle keyspace (lestables et données).
-- Lancer :  docker compose exec -T cassandra cqlsh -f /cql/10_teardown.cql
DROP KEYSPACE IF EXISTS atelier;

/* Cassandra crée un instantané (snapshot) lors d'un DROP (option auto_snapshot). 
Les données restent donc sur le volume. Pour un effacement réel, par exemple dans
une démonstration RGPD, utiliser `docker compose down -v`, ce qui supprime le volume. */