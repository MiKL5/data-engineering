# Conformité RGPD (privacy by design)<a href="../../"><img src="https://upload.wikimedia.org/wikipedia/commons/5/5e/Cassandra_logo.svg" alt="Cassandra" height="64" align="right"></a>
Principe | Mise en œuvre
---|---
Pseudonymisation | HMAC-SHA256 salé (`src/privacy.py`)
Limitation de conservation | TTL de 365 jours
Minimisation | Aucun nom, e-mail ni géolocalisation stockés
Effacement | `effacer_utilisateur()`
Sécurité | Port lié à 127.0.0.1, sel hors dépôt
## Points d'attention
* Une note libre peut contenir des données de santé (art. 9) : catégorie particulière, consentement explicite exigé en cas d'usage réel.
* Une pseudonymisation reste une donnée personnelle (considérant 26).
* Usage réel : AIPD (art. 35), registre des traitements (art. 30).
* Les tombstones et sauvegardes retardent l'effacement physique.
* Projet strictement pédagogique, avec données fictives uniquement.