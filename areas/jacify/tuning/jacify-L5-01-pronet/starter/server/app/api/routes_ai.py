from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import ai_service, internal_owner
from app.db import get_db
from app.schemas.ai import AskRequestDto, AskResponseDto, SearchPeopleResultDto
from app.services.ai_service import AiService
from app.services.network_service import NetworkService

router = APIRouter(tags=["ai"])


@router.post("/api/ai/ask", response_model=AskResponseDto)
def ask(body: AskRequestDto, svc: AiService = Depends(ai_service)) -> AskResponseDto:
    return AskResponseDto(answer=svc.ask(body.question))


@router.get("/internal/people/search", response_model=SearchPeopleResultDto)
def search_people(skill: str, owner_id: int = Depends(internal_owner),
                  db: Session = Depends(get_db)) -> SearchPeopleResultDto:
    """The search_people tool, called back by the AI service while it answers a question."""
    return SearchPeopleResultDto(names=NetworkService(db, owner_id).search_people(skill))
