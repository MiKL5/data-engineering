import random
from   datetime    import datetime, timedelta, timezone
from   .privacy    import pseudonymiser
from   .repository import Repository

EMOTIONS = {-4: "anxiété", -2: "lassitude", 0: "neutralité", 2: "curiosité", 4: "émerveillement"}
TAGS     = ["portrait", "paysage", "macro", "cactus", "gothique", "nocturne", "architecture"]


def peupler(repo: Repository, utilisateurs=("alice", "bastien", "chloé"), jours=14, graine=42):
    rnd        = random.Random(graine)      # reproductibilité scientifique
    maintenant = datetime.now(timezone.utc)
    for nom in utilisateurs:
        pid = pseudonymiser(nom)
        for d in range(jours):
            for _ in range(rnd.randint(1, 3)):
                quand = maintenant - timedelta(days=d, hours=rnd.randint(0, 20))
                v = rnd.choice(list(EMOTIONS))
                repo.ajouter_humeur(pid, quand, v, EMOTIONS[v])
        for i in range(20):
            quand = maintenant - timedelta(days=rnd.randint(0, 60), minutes=rnd.randint(0, 1000))
            repo.ajouter_photo(pid, quand, f"Cliché {i:02d}", rnd.choice([100, 400, 1600, 6400]),
                               rnd.choice([1.8, 2.8, 5.6, 11.0]), rnd.choice([24, 35, 50, 85]),
                               set(rnd.sample(TAGS, rnd.randint(1, 3))))