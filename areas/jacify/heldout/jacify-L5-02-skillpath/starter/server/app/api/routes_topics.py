from fastapi import APIRouter, Depends, Response, status

from app.api.deps import topic_service
from app.schemas.topic import (
    LearnedDto,
    OkDto,
    ResourceCreateDto,
    TopicCreateDto,
    TopicSummaryDto,
    TopicViewDto,
)
from app.services.errors import Conflict, NotFound, ServiceError
from app.services.topic_service import TopicService

router = APIRouter(prefix="/api", tags=["topics"])


@router.get("/topics", response_model=list[TopicSummaryDto])
def list_topics(svc: TopicService = Depends(topic_service)) -> list[TopicSummaryDto]:
    return svc.list_topics()


@router.post("/topics", response_model=TopicSummaryDto, status_code=status.HTTP_201_CREATED)
def add_topic(body: TopicCreateDto, svc: TopicService = Depends(topic_service)) -> TopicSummaryDto:
    made = svc.add_topic(body.name, body.summary, body.hours, body.tags)
    if made is None:
        raise Conflict("blank or duplicate name, or negative hours")
    return made


@router.get("/topics/{topic_id}", response_model=TopicViewDto)
def get_topic(topic_id: str, svc: TopicService = Depends(topic_service)) -> TopicViewDto:
    view = svc.get_topic(topic_id)
    if view is None:
        raise NotFound("no such topic")
    return view


@router.delete("/topics/{topic_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_topic(topic_id: str, svc: TopicService = Depends(topic_service)) -> Response:
    if not svc.remove_topic(topic_id):
        raise NotFound("no such topic")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.put("/topics/{topic_id}/learned", response_model=OkDto)
def set_learned(topic_id: str, body: LearnedDto, svc: TopicService = Depends(topic_service)) -> OkDto:
    if not svc.set_learned(topic_id, body.learned):
        raise NotFound("no such topic")
    return OkDto(ok=True)


@router.post("/topics/{topic_id}/resources", response_model=OkDto)
def add_resource(topic_id: str, body: ResourceCreateDto, svc: TopicService = Depends(topic_service)) -> OkDto:
    if not svc.add_resource(topic_id, body.title, body.url):
        raise ServiceError("unknown topic, or empty title or url")
    return OkDto(ok=True)


@router.get("/tags/{tag}/topics", response_model=list[TopicSummaryDto])
def tagged(tag: str, svc: TopicService = Depends(topic_service)) -> list[TopicSummaryDto]:
    return svc.tagged(tag)
