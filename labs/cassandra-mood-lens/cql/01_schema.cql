/* En CQL, les noms de keyspace et de table sont sensibles à la casse s'ils sont entre guillemets.
   Et les instructions ne sont pas finies sans point-virgule (;) contrairement au SQL. */

-- Environnement de DÉVELOPPEMENT : un seul nœud => replication_factor = 1.
-- En production : NetworkTopologyStrategy, RF >= 3 par datacenter.

CREATE KEYSPACE IF NOT EXISTS atelier
    WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};

USE atelier;

-- Q1 : « Quelles humeurs a saisies l'utilisateur X le jour J ? »
-- Partition = (utilisateur, jour) : bornée, ~quelques lignes par jour.
-- TTL de 365 jours : limitation de la conservation (RGPD art. 5.1.e).
CREATE TABLE IF NOT EXISTS humeurs_par_jour (
    pseudo_id  text,
    jour       date,
    horodatage timestamp,
    valence    int,        -- de -5 (très négatif) à +5 (très positif)
    emotion    text,
    note       text,
    PRIMARY KEY ((pseudo_id, jour), horodatage)
) WITH CLUSTERING ORDER BY (horodatage DESC)
    AND default_time_to_live = 31536000;

-- Index « manuel » des jours actifs : indispensable pour l'effacement
-- (on ne peut pas supprimer une partition dont on ignore la clé).
CREATE TABLE IF NOT EXISTS jours_actifs (
    pseudo_id text,
    jour      date,
    PRIMARY KEY ((pseudo_id), jour)
) WITH CLUSTERING ORDER BY (jour DESC)
    AND default_time_to_live = 31536000;

-- Q2 : « Mes dernières photos »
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

-- Q3 : « Photos portant le tag T » — dénormalisation volontaire
CREATE TABLE IF NOT EXISTS photos_par_tag (
    tag       text,
    pris_le   timestamp,
    photo_id  uuid,
    pseudo_id text,
    titre     text,
    PRIMARY KEY ((tag), pris_le, photo_id)
) WITH CLUSTERING ORDER BY (pris_le DESC, photo_id ASC);