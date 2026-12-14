from fastapi import APIRouter, WebSocket

router = APIRouter()


@router.websocket("/v1/flux")
async def flux(websocket: WebSocket) -> None:
    """Pousse un message au téléphone quand il est connecté.

    Refus : identité inconnue.
    """
    await websocket.accept()
    await websocket.send_json({"detail": "route non implementee"})
    await websocket.close()
