"""The two model features. The model calls themselves live in the AI service."""

from sqlalchemy.orm import Session

from app.clients.ai_client import AiClient, AiServiceError, UnparseableAnswer
from app.mappers.job_mapper import to_fit_payload
from app.mappers.person_mapper import parse_id
from app.repositories.job_repository import JobRepository
from app.repositories.person_repository import PersonRepository
from app.schemas.ai import FitDto
from app.services.errors import UpstreamError


class AiService:
    def __init__(self, db: Session, owner_id: int, client: AiClient) -> None:
        self.owner_id = owner_id
        self.client = client
        self.jobs = JobRepository(db)
        self.people = PersonRepository(db)

    def job_fit(self, job_id: str, person_id: str) -> FitDto | None:
        job = self.jobs.for_owner(self.owner_id, parse_id(job_id))
        person = self.people.for_owner(self.owner_id, parse_id(person_id))
        if job is None or person is None:
            return None
        try:
            raw = self.client.fit(to_fit_payload(job, person), self.owner_id)
        except UnparseableAnswer:
            return None
        except AiServiceError as exc:
            raise UpstreamError(str(exc)) from exc
        return FitDto(score=int(raw["score"]), reasons=[str(r) for r in raw.get("reasons", [])])

    def ask(self, question: str) -> str:
        try:
            return self.client.ask(question, self.owner_id)
        except AiServiceError as exc:
            raise UpstreamError(str(exc)) from exc
