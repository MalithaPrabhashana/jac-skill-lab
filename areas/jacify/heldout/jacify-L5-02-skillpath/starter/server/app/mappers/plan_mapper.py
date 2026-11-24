"""Payloads for the AI service and its answers back into DTOs."""

from app.models import Topic
from app.schemas.ai import PlanDto


def to_plan_payload(topic: Topic, still_to_learn: list[str]) -> dict:
    return {
        "topic": {"name": topic.name, "summary": topic.summary, "hours": topic.hours},
        "still_to_learn": list(still_to_learn),
    }


def to_plan_dto(raw: dict) -> PlanDto:
    return PlanDto(sessions=[str(s) for s in raw.get("sessions", [])], hours=int(raw["hours"]))
