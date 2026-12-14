from fastapi import APIRouter

from app.routes.attente import non_implementee

router = APIRouter()


@router.post("/v1/boite/{peer_id}")
def deposer(peer_id: str) -> None:
    """Stocke des octets chiffrés pour un destinataire, avec une date d'expiration.

    Corps et refus : docs/CONTRAT_ROUTEUR_SERVEUR.md. Ne pas lire ces octets.
    """
    del peer_id
    non_implementee()


@router.get("/v1/boite/{peer_id}")
def retirer(peer_id: str) -> None:
    """Rend les messages en attente et les retire.

    Réponse et refus : docs/CONTRAT_ROUTEUR_SERVEUR.md.
    """
    del peer_id
    non_implementee()
