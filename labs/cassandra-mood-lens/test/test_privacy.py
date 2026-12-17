from src.privacy import pseudonymiser


def test_deterministe():
    assert pseudonymiser("Alice", "s") == pseudonymiser(" alice ", "s")


def test_sel_different_donne_pseudo_different():
    assert pseudonymiser("alice", "a") != pseudonymiser("alice", "b")


def test_longueur():
    assert len(pseudonymiser("alice")) == 32