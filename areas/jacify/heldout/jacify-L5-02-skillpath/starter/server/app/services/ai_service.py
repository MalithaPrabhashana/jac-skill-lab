"""The two model features. The model calls themselves live in the AI service."""

from sqlalchemy.orm import Session

from app.clients.ai_client import AiClient, AiServiceError, UnparseableAnswer
from app.mappers.plan_mapper import to_plan_dto, to_plan_payload
from app.schemas.ai import PlanDto
from app.services.errors import UpstreamError
from app.services.path_service import PathService


class AiService:
    def __init__(self, db: Session, owner_id: int, client: AiClient) -> None:
        self.owner_id = owner_id
        self.client = client
        self.paths = PathService(db, owner_id)

    def study_plan(self, topic_id: str) -> PlanDto | None:
        topic = self.paths.find(topic_id)
        if topic is None:
            return None
        still = [name for name in self.paths.study_order(topic_id) if name != topic.name]
        try:
            raw = self.client.plan(to_plan_payload(topic, still), self.owner_id)
        except UnparseableAnswer:
            return None
        except AiServiceError as exc:
            raise UpstreamError(str(exc)) from exc
        return to_plan_dto(raw)

    def ask(self, question: str) -> str:
        try:
            return self.client.ask(question, self.owner_id)
        except AiServiceError as exc:
            raise UpstreamError(str(exc)) from exc
