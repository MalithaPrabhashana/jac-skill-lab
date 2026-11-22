"""ORM rows to DTOs and back for people."""

from app.models import Person
from app.schemas.person import PersonSummaryDto, PersonViewDto


def to_summary_dto(person: Person) -> PersonSummaryDto:
    return PersonSummaryDto(id=str(person.id), name=person.name)


def to_summary_dtos(people: list[Person]) -> list[PersonSummaryDto]:
    return [to_summary_dto(p) for p in sorted(people, key=lambda p: p.name.lower())]


def to_view_dto(person: Person, connections: list[Person]) -> PersonViewDto:
    job = person.employment
    return PersonViewDto(
        id=str(person.id),
        name=person.name,
        headline=person.headline,
        skills=list(person.skills),
        company=job.company.name if job is not None else "",
        title=job.title if job is not None else "",
        connections=to_summary_dtos(connections),
    )


def skills_to_csv(skills: list[str]) -> str:
    return ",".join(skills)


def parse_id(raw: str) -> int | None:
    """Public ids are strings; rows use integer keys."""
    raw = (raw or "").strip()
    return int(raw) if raw.isdigit() else None
