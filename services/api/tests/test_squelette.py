from datetime import datetime, timezone

from fastapi.testclient import TestClient

from app import memoire
from app.main import create_app
from app.signature import SignatureNonDisponible, verifier_signature

client = TestClient(create_app())


def test_sante() -> None:
    reponse = client.get("/sante")
    assert reponse.status_code == 200
    assert reponse.json() == {"statut": "ok"}


def test_identites_en_attente() -> None:
    reponse = client.post("/v1/identites")
    assert reponse.status_code == 501


def test_depot_en_attente() -> None:
    reponse = client.post("/v1/boite/aabbccdd")
    assert reponse.status_code == 501


def test_lecture_en_attente() -> None:
    reponse = client.get("/v1/boite/aabbccdd")
    assert reponse.status_code == 501


def test_flux_en_attente() -> None:
    with client.websocket_connect("/v1/flux") as socket:
        assert socket.receive_json() == {"detail": "route non implementee"}


def test_fonctions_partagees_sont_appelables() -> None:
    memoire.retirer_expires("aabbccdd", datetime.now(timezone.utc))
    memoire.pousser("aabbccdd", "AAAA")


def test_verifier_signature_pas_encore_branchee() -> None:
    try:
        verifier_signature(b"entete")
    except SignatureNonDisponible:
        return
    raise AssertionError("verifier_signature doit refuser tant que le format n'est pas livre")
