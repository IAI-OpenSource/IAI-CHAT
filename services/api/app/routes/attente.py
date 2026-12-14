from fastapi import HTTPException


def non_implementee() -> None:
    raise HTTPException(status_code=501, detail="route non implementee")
