from   __future__        import annotations
import uuid
from   datetime          import date, datetime
from   cassandra.cluster import Cluster, Session
from   cassandra.query   import BatchStatement, BatchType
from   .                 import config

def connecter() -> tuple[Cluster, Session]:
    cluster = Cluster(config.HOSTS, port=config.PORT)
    return cluster, cluster.connect(config.KEYSPACE)


class Repository:
    """Requêtes préparées : parsing unique côté serveur, protection contre l'injection CQL."""

    def __init__(self, session: Session):
        self.s = session
        p = session.prepare
        self._ins_humeur = p(
            "INSERT INTO humeurs_par_jour (pseudo_id, jour, horodatage, valence, emotion, note) "
            "VALUES (?, ?, ?, ?, ?, ?)")
        self._ins_jour = p("INSERT INTO jours_actifs (pseudo_id, jour) VALUES (?, ?)")
        self._sel_humeurs = p(
            "SELECT horodatage, valence, emotion, note FROM humeurs_par_jour "
            "WHERE pseudo_id = ? AND jour = ?")
        self._sel_jours = p("SELECT jour FROM jours_actifs WHERE pseudo_id = ?")
        self._del_humeurs = p("DELETE FROM humeurs_par_jour WHERE pseudo_id = ? AND jour = ?")
        self._del_jours = p("DELETE FROM jours_actifs WHERE pseudo_id = ?")
        self._ins_photo = p(
            "INSERT INTO photos_par_utilisateur "
            "(pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags) "
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?)")
        self._ins_tag = p(
            "INSERT INTO photos_par_tag (tag, pris_le, photo_id, pseudo_id, titre) "
            "VALUES (?, ?, ?, ?, ?)")
        self._sel_photos = p(
            "SELECT pris_le, photo_id, titre, iso, ouverture, focale_mm, tags "
            "FROM photos_par_utilisateur WHERE pseudo_id = ? LIMIT ?")
        self._sel_tag = p(
            "SELECT pris_le, photo_id, pseudo_id, titre FROM photos_par_tag "
            "WHERE tag = ? LIMIT ?")
        self._del_photos = p("DELETE FROM photos_par_utilisateur WHERE pseudo_id = ?")
        self._del_tag = p(
            "DELETE FROM photos_par_tag WHERE tag = ? AND pris_le = ? AND photo_id = ?")

    # Écritures
    def ajouter_humeur(self, pseudo_id: str, quand: datetime, valence: int,
                       emotion: str, note: str = "") -> None:
        if not -5 <= valence <= 5:
            raise ValueError("valence doit appartenir à [-5, 5]")
        jour = quand.date()
        batch = BatchStatement(batch_type=BatchType.LOGGED)  # atomicité multi-partitions
        batch.add(self._ins_humeur, (pseudo_id, jour, quand, valence, emotion, note))
        batch.add(self._ins_jour, (pseudo_id, jour))
        self.s.execute(batch)

    def ajouter_photo(self, pseudo_id: str, pris_le: datetime, titre: str, iso: int,
                      ouverture: float, focale_mm: int, tags: set[str]) -> uuid.UUID:
        photo_id = uuid.uuid4()
        tags  = {t.strip().lower() for t in tags if t.strip()}
        batch = BatchStatement(batch_type=BatchType.LOGGED)
        batch.add(self._ins_photo,
                  (pseudo_id, pris_le, photo_id, titre, iso, ouverture, focale_mm, tags))
        for t in tags:
            batch.add(self._ins_tag, (t, pris_le, photo_id, pseudo_id, titre))
        self.s.execute(batch)
        return photo_id

    # Lectures
    def humeurs_du_jour(self, pseudo_id: str, jour: date):
        return list(self.s.execute(self._sel_humeurs, (pseudo_id, jour)))

    def valence_moyenne(self, pseudo_id: str, jours: int = 7) -> float | None:
        """Agrégation côté client : une partition lue par jour (jamais de scan global)."""
        valeurs = []
        for ligne in self.s.execute(self._sel_jours, (pseudo_id,)):
            if len(valeurs) >= 10_000:
                break
            valeurs += [h.valence for h in self.s.execute(self._sel_humeurs, (pseudo_id, ligne.jour))]
            jours -= 1
            if jours <= 0:
                break
        return sum(valeurs) / len(valeurs) if valeurs else None

    def photos_recentes(self, pseudo_id: str, limite: int = 5):
        return list(self.s.execute(self._sel_photos, (pseudo_id, limite)))

    def photos_par_tag(self, tag: str, limite: int = 5):
        return list(self.s.execute(self._sel_tag, (tag.lower(), limite)))

    # Le droit à l'effacement
    def effacer_utilisateur(self, pseudo_id: str) -> dict[str, int]:
        nb_jours = nb_photos = 0
        for ligne in list(self.s.execute(self._sel_jours, (pseudo_id,))):
            self.s.execute(self._del_humeurs, (pseudo_id, ligne.jour))
            nb_jours += 1
        self.s.execute(self._del_jours, (pseudo_id,))
        for ph in list(self.s.execute(self._sel_photos, (pseudo_id, 100_000))):
            for t in (ph.tags or []):
                self.s.execute(self._del_tag, (t, ph.pris_le, ph.photo_id))
            nb_photos += 1
        self.s.execute(self._del_photos, (pseudo_id,))
        return {"jours_supprimes": nb_jours, "photos_supprimees": nb_photos}