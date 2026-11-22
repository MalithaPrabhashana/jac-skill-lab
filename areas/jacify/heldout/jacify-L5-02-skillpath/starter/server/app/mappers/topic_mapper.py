"""ORM rows to DTOs and back for topics."""

from app.mappers.resource_mapper import to_resource_dtos
from app.models import Topic
from app.schemas.topic import TopicSummaryDto, TopicViewDto


def to_summary_dto(topic: Topic) -> TopicSummaryDto:
    return TopicSummaryDto(id=str(topic.id), name=topic.name, learned=topic.learned)


def to_summary_dtos(topics: list[Topic]) -> list[TopicSummaryDto]:
    return [to_summary_dto(t) for t in sorted(topics, key=lambda t: t.name.lower())]


def to_view_dto(topic: Topic, tags: list[str], requires: list[Topic], unlocks: list[Topic]) -> TopicViewDto:
    return TopicViewDto(
        id=str(topic.id),
        name=topic.name,
        summary=topic.summary,
        hours=topic.hours,
        tags=sorted(tags),
        learned=topic.learned,
        requires=to_summary_dtos(requires),
        unlocks=to_summary_dtos(unlocks),
        resources=to_resource_dtos(list(topic.resources)),
    )


def clean_tags(tags: list[str]) -> list[str]:
    out: list[str] = []
    for raw in tags:
        tag = raw.strip().lower()
        if tag and tag not in out:
            out.append(tag)
    return out


def parse_id(raw: str) -> int | None:
    """Public ids are strings; rows use integer keys."""
    raw = (raw or "").strip()
    return int(raw) if raw.isdigit() else None
