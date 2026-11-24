from fastapi import APIRouter, Depends, Query, Response, status

from app.api.deps import path_service
from app.schemas.path import PrerequisiteCreateDto
from app.schemas.topic import OkDto, TopicSummaryDto
from app.services.errors import Conflict, NotFound
from app.services.path_service import PathService

router = APIRouter(prefix="/api", tags=["paths"])


@router.post("/topics/{topic_id}/prerequisites", response_model=OkDto)
def add_prerequisite(topic_id: str, body: PrerequisiteCreateDto,
                     svc: PathService = Depends(path_service)) -> OkDto:
    if not svc.add_prerequisite(topic_id, body.requires_id):
        raise Conflict("cannot add prerequisite")
    return OkDto(ok=True)


@router.delete("/topics/{topic_id}/prerequisites/{requires_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_prerequisite(topic_id: str, requires_id: str, svc: PathService = Depends(path_service)) -> Response:
    if not svc.remove_prerequisite(topic_id, requires_id):
        raise NotFound("not a prerequisite")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/topics/{topic_id}/prerequisites", response_model=list[str])
def prerequisites(topic_id: str, depth: int = Query(default=1),
                  svc: PathService = Depends(path_service)) -> list[str]:
    return svc.prerequisites(topic_id, depth)


@router.get("/topics/{topic_id}/study-order", response_model=list[str])
def study_order(topic_id: str, svc: PathService = Depends(path_service)) -> list[str]:
    return svc.study_order(topic_id)


@router.get("/topics/{topic_id}/related", response_model=list[str])
def related(topic_id: str, svc: PathService = Depends(path_service)) -> list[str]:
    return svc.related(topic_id)


@router.get("/ready", response_model=list[TopicSummaryDto])
def ready(svc: PathService = Depends(path_service)) -> list[TopicSummaryDto]:
    return svc.ready()
