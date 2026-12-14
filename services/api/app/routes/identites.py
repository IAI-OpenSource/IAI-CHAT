from fastapi import APIRouter

from app.routes.attente import non_implementee

router = APIRouter()


@router.post("/v1/identites")
def inscrire() -> None:
    """Enregistre une clé publique et son jeton de notification.

    L'inscription prouve qu'on possède la clé.
    Refus : preuve fausse, clé déjà enregistrée autrement.
    """
    non_implementee()
