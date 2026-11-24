from fastapi import APIRouter, Depends

from app.api.deps import ai_service
from app.schemas.ai import AskRequestDto, AskResponseDto, PlanDto
from app.services.ai_service import AiService

router = APIRouter(prefix="/api", tags=["ai"])


@router.post("/topics/{topic_id}/plan", response_model=PlanDto | None)
def study_plan(topic_id: str, svc: AiService = Depends(ai_service)) -> PlanDto | None:
    return svc.study_plan(topic_id)


@router.post("/ai/ask", response_model=AskResponseDto)
def ask(body: AskRequestDto, svc: AiService = Depends(ai_service)) -> AskResponseDto:
    return AskResponseDto(answer=svc.ask(body.question))
