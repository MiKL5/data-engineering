-- Requêtes de démonstration, à rejouer à la main dans cqlsh.
-- Lancement :  docker compose exec cassandra cqlsh
-- Puis      :  SOURCE '/cql/02_queries.cql';
-- Remplace <PSEUDO_ID> par une valeur obtenue à la requête Q0.

USE atelier;

-- Q0 : découvrir des partitions existantes (parcours complet, acceptable en dev seulement)
SELECT DISTINCT pseudo_id, jour FROM humeurs_par_jour LIMIT 5;

-- Q1 : humeurs d'un utilisateur pour un jour donné (partition complète, ordre antéchronologique)
SELECT horodatage, valence, emotion
FROM humeurs_par_jour
WHERE pseudo_id = '<PSEUDO_ID>' AND jour = '2026-12-16';

-- Q1 bis : durée de conservation restante (secondes) : preuve du TTL (RGPD art. 5.1.e)
SELECT horodatage, TTL(valence) AS secondes_restantes
FROM humeurs_par_jour
WHERE pseudo_id = '<PSEUDO_ID>' AND jour = '2026-12-16'
LIMIT 3;

-- Q2 : dernières photos d'un utilisateur (clustering DESC sur pris_le)
SELECT pris_le, titre, iso, ouverture, focale_mm, tags
FROM photos_par_utilisateur
WHERE pseudo_id = '<PSEUDO_ID>'
LIMIT 5;

-- Q3 : photos portant un tag (table dénormalisée, une partition par tag)
SELECT pris_le, titre, pseudo_id
FROM photos_par_tag
WHERE tag = 'cactus'
LIMIT 5;

-- Contre-exemple pédagogique : à décommenter pour observer le refus du moteur.
-- Le WHERE ne cible aucune clé de partition, donc CQL exige ALLOW FILTERING.
-- SELECT * FROM humeurs_par_jour WHERE emotion = 'anxiété';