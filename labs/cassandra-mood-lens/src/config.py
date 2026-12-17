import os

HOSTS    = os.environ.get("CASSANDRA_HOSTS", "127.0.0.1").split(",")
PORT     = int(os.environ.get("CASSANDRA_PORT", "9042"))
KEYSPACE = os.environ.get("CASSANDRA_KEYSPACE", "atelier")
# Sel secret de pseudonymisation : à ne JAMAIS committer.
PSEUDO_SALT = os.environ.get("PSEUDO_SALT", "dev-only-change-me")