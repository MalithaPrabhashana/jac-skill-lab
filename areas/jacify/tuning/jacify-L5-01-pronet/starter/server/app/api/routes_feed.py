from fastapi import APIRouter, Depends, status

from app.api.deps import feed_service
from app.schemas.person import OkDto
from app.schemas.post import PostCreateDto, PostViewDto
from app.services.errors import ServiceError
from app.services.feed_service import FeedService

router = APIRouter(prefix="/api/people/{person_id}", tags=["feed"])


@router.post("/posts", response_model=OkDto, status_code=status.HTTP_201_CREATED)
def add_post(person_id: str, body: PostCreateDto, svc: FeedService = Depends(feed_service)) -> OkDto:
    if not svc.add_post(person_id, body.text):
        raise ServiceError("unknown person or empty post")
    return OkDto(ok=True)


@router.get("/feed", response_model=list[PostViewDto])
def feed(person_id: str, svc: FeedService = Depends(feed_service)) -> list[PostViewDto]:
    return svc.feed(person_id)
