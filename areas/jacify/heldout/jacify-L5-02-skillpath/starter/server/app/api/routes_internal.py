"""Endpoints only the AI service calls, while it runs a tool for one owner."""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import internal_owner
from app.db import get_db
from app.schemas.ai import NeedsFirstResultDto
from app.services.path_service import PathService

router = APIRouter(prefix="/internal", tags=["internal"])


@router.get("/topics/needs-first", response_model=NeedsFirstResultDto)
def needs_first(topic: str, owner_id: int = Depends(internal_owner),
                db: Session = Depends(get_db)) -> NeedsFirstResultDto:
    """The needs_first tool, called back by the AI service while it answers a question."""
    return NeedsFirstResultDto(names=PathService(db, owner_id).needs_first(topic))
