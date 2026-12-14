from fastapi import APIRouter

from app.routes.attente import non_implementee

router = APIRouter()


@router.post("/v1/identites")
def inscrire() -> None:
    """Enregistre une clé publique et son jeton de notification.

    Corps et refus : docs/CONTRAT_ROUTEUR_SERVEUR.md.
    """
    non_implementee()
