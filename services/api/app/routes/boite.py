from fastapi import APIRouter

from app.routes.attente import non_implementee

router = APIRouter()


@router.post("/v1/boite/{peer_id}")
def deposer(peer_id: str) -> None:
    """Stocke des octets chiffrés pour un destinataire, avec une date d'expiration.

    Le serveur ne lit pas ces octets.
    Refus : destinataire inconnu, message trop gros.
    """
    del peer_id
    non_implementee()


@router.get("/v1/boite/{peer_id}")
def retirer(peer_id: str) -> None:
    """Rend les messages en attente et les retire.

    Refus : le demandeur n'est pas le destinataire.
    """
    del peer_id
    non_implementee()
