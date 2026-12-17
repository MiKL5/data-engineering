/* 03_seed.cql : jeu de données de démonstration, idempotent (clés fixes, upsert).
   Utiliser : docker compose exec -T cassandra cqlsh -f /cql/03_seed.cql
   Prérequis : 01_schema.cql déjà exécuté. */

USE atelier;

-- Humeurs de demo_alice
BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_alice', '2026-12-14', '2026-12-14 08:30:00+0000', -1, 'fatigue', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_alice', '2026-12-14', '2026-12-14 19:45:00+0000', 1, 'sérénité', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_alice', '2026-12-14');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_alice', '2026-12-15', '2026-12-15 08:30:00+0000', -2, 'stress', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_alice', '2026-12-15', '2026-12-15 19:45:00+0000', 2, 'enthousiasme', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_alice', '2026-12-15');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_alice', '2026-12-16', '2026-12-16 08:30:00+0000', 2, 'joie', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_alice', '2026-12-16', '2026-12-16 19:45:00+0000', 2, 'joie', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_alice', '2026-12-16');
APPLY BATCH;

-- Photos de demo_alice
BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_alice', '2026-12-14 10:00:00+0000', 11c08a17-8237-5c10-914d-1c96b2d6927c, 'Cactus au soleil', 100, 4.0, 24, {'cactus', 'jardin'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('cactus', '2026-12-14 10:00:00+0000', 11c08a17-8237-5c10-914d-1c96b2d6927c, 'demo_alice', 'Cactus au soleil');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('jardin', '2026-12-14 10:00:00+0000', 11c08a17-8237-5c10-914d-1c96b2d6927c, 'demo_alice', 'Cactus au soleil');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_alice', '2026-12-15 11:00:00+0000', fd2ba7cb-dccb-540c-b37f-af3291127484, 'Portrait en contre-jour', 200, 1.8, 24, {'portrait', 'noir-et-blanc'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('portrait', '2026-12-15 11:00:00+0000', fd2ba7cb-dccb-540c-b37f-af3291127484, 'demo_alice', 'Portrait en contre-jour');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('noir-et-blanc', '2026-12-15 11:00:00+0000', fd2ba7cb-dccb-540c-b37f-af3291127484, 'demo_alice', 'Portrait en contre-jour');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_alice', '2026-12-16 12:00:00+0000', fe7e84e6-f55c-559a-a5ba-4170e666efc5, 'Aube sur la mer', 800, 5.6, 24, {'mer', 'lever-de-soleil'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('mer', '2026-12-16 12:00:00+0000', fe7e84e6-f55c-559a-a5ba-4170e666efc5, 'demo_alice', 'Aube sur la mer');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('lever-de-soleil', '2026-12-16 12:00:00+0000', fe7e84e6-f55c-559a-a5ba-4170e666efc5, 'demo_alice', 'Aube sur la mer');
APPLY BATCH;

-- Humeurs de demo_bastien
BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_bastien', '2026-12-14', '2026-12-14 08:30:00+0000', 1, 'sérénité', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_bastien', '2026-12-14', '2026-12-14 19:45:00+0000', 2, 'joie', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_bastien', '2026-12-14');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_bastien', '2026-12-15', '2026-12-15 08:30:00+0000', 1, 'curiosité', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_bastien', '2026-12-15', '2026-12-15 19:45:00+0000', -2, 'stress', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_bastien', '2026-12-15');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_bastien', '2026-12-16', '2026-12-16 08:30:00+0000', 2, 'joie', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_bastien', '2026-12-16', '2026-12-16 19:45:00+0000', 1, 'curiosité', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_bastien', '2026-12-16');
APPLY BATCH;

-- Photos de demo_bastien
BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_bastien', '2026-12-14 10:00:00+0000', f96cbe37-620f-5ebe-bb09-fc771acd68ea, 'Portrait en contre-jour', 100, 2.8, 24, {'portrait', 'noir-et-blanc'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('portrait', '2026-12-14 10:00:00+0000', f96cbe37-620f-5ebe-bb09-fc771acd68ea, 'demo_bastien', 'Portrait en contre-jour');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('noir-et-blanc', '2026-12-14 10:00:00+0000', f96cbe37-620f-5ebe-bb09-fc771acd68ea, 'demo_bastien', 'Portrait en contre-jour');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_bastien', '2026-12-15 11:00:00+0000', b36af99e-d9dc-522c-8e60-a68701ff52ae, 'Aube sur la mer', 800, 1.8, 35, {'mer', 'lever-de-soleil'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('mer', '2026-12-15 11:00:00+0000', b36af99e-d9dc-522c-8e60-a68701ff52ae, 'demo_bastien', 'Aube sur la mer');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('lever-de-soleil', '2026-12-15 11:00:00+0000', b36af99e-d9dc-522c-8e60-a68701ff52ae, 'demo_bastien', 'Aube sur la mer');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_bastien', '2026-12-16 12:00:00+0000', 55910425-836f-5eb1-aa04-65cd6adbf3a3, 'Pluie sur la ville', 100, 2.8, 50, {'rue', 'nuit'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('rue', '2026-12-16 12:00:00+0000', 55910425-836f-5eb1-aa04-65cd6adbf3a3, 'demo_bastien', 'Pluie sur la ville');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('nuit', '2026-12-16 12:00:00+0000', 55910425-836f-5eb1-aa04-65cd6adbf3a3, 'demo_bastien', 'Pluie sur la ville');
APPLY BATCH;

-- Humeurs de demo_chloe
BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_chloe', '2026-12-14', '2026-12-14 08:30:00+0000', -2, 'stress', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_chloe', '2026-12-14', '2026-12-14 19:45:00+0000', 1, 'sérénité', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_chloe', '2026-12-14');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_chloe', '2026-12-15', '2026-12-15 08:30:00+0000', 1, 'curiosité', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_chloe', '2026-12-15', '2026-12-15 19:45:00+0000', 2, 'joie', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_chloe', '2026-12-15');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_chloe', '2026-12-16', '2026-12-16 08:30:00+0000', 1, 'curiosité', 'Note de démonstration');
    INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) VALUES ('demo_chloe', '2026-12-16', '2026-12-16 19:45:00+0000', -1, 'fatigue', 'Note de démonstration');
    INSERT INTO jours_actifs (pseudo_id, jour) VALUES ('demo_chloe', '2026-12-16');
APPLY BATCH;

-- Photos de demo_chloe
BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_chloe', '2026-12-14 10:00:00+0000', 937a7275-db55-5799-a8fe-96a5aacb2e25, 'Aube sur la mer', 200, 1.8, 35, {'mer', 'lever-de-soleil'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('mer', '2026-12-14 10:00:00+0000', 937a7275-db55-5799-a8fe-96a5aacb2e25, 'demo_chloe', 'Aube sur la mer');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('lever-de-soleil', '2026-12-14 10:00:00+0000', 937a7275-db55-5799-a8fe-96a5aacb2e25, 'demo_chloe', 'Aube sur la mer');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_chloe', '2026-12-15 11:00:00+0000', b8b22ca4-d901-5f3b-9303-c72956bb24ee, 'Pluie sur la ville', 400, 1.8, 24, {'rue', 'nuit'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('rue', '2026-12-15 11:00:00+0000', b8b22ca4-d901-5f3b-9303-c72956bb24ee, 'demo_chloe', 'Pluie sur la ville');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('nuit', '2026-12-15 11:00:00+0000', b8b22ca4-d901-5f3b-9303-c72956bb24ee, 'demo_chloe', 'Pluie sur la ville');
APPLY BATCH;

BEGIN BATCH
    INSERT INTO photos_par_utilisateur (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) VALUES ('demo_chloe', '2026-12-16 12:00:00+0000', ce3dbe5f-8f72-507f-a013-32ed84bf9884, 'Sommet dans les nuages', 100, 2.8, 85, {'montagne', 'randonnée'});
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('montagne', '2026-12-16 12:00:00+0000', ce3dbe5f-8f72-507f-a013-32ed84bf9884, 'demo_chloe', 'Sommet dans les nuages');
    INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) VALUES ('randonnée', '2026-12-16 12:00:00+0000', ce3dbe5f-8f72-507f-a013-32ed84bf9884, 'demo_chloe', 'Sommet dans les nuages');
APPLY BATCH;
