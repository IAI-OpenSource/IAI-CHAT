from fastapi import FastAPI

from app.routes.boite import router as boite
from app.routes.flux import router as flux
from app.routes.identites import router as identites


def sante() -> dict[str, str]:
    return {"statut": "ok"}


def create_app() -> FastAPI:
    application = FastAPI(title="IAI-CHAT")
    application.add_api_route("/sante", sante, methods=["GET"])
    application.include_router(identites)
    application.include_router(boite)
    application.include_router(flux)
    return application


app = create_app()
