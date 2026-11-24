"""People, connections and jobs for one owner."""

from sqlalchemy.orm import Session

from app.mappers.person_mapper import parse_id, skills_to_csv, to_summary_dto, to_summary_dtos, to_view_dto
from app.models import Person
from app.repositories.company_repository import CompanyRepository, EmploymentRepository
from app.repositories.connection_repository import ConnectionRepository
from app.repositories.person_repository import PersonRepository
from app.repositories.post_repository import PostRepository
from app.schemas.person import PersonSummaryDto, PersonViewDto


def clean_skills(skills: list[str]) -> list[str]:
    out: list[str] = []
    for raw in skills:
        skill = raw.strip().lower()
        if skill and skill not in out:
            out.append(skill)
    return out


class PersonService:
    def __init__(self, db: Session, owner_id: int) -> None:
        self.db = db
        self.owner_id = owner_id
        self.people = PersonRepository(db)
        self.connections = ConnectionRepository(db)
        self.companies = CompanyRepository(db)
        self.employments = EmploymentRepository(db)
        self.posts = PostRepository(db)

    def find(self, person_id: str) -> Person | None:
        return self.people.for_owner(self.owner_id, parse_id(person_id))

    def neighbours(self, person: Person) -> list[Person]:
        return self.people.many(self.connections.neighbour_ids(person.id))

    def add_person(self, name: str, headline: str, skills: list[str]) -> PersonSummaryDto | None:
        clean = name.strip()
        if not clean or self.people.by_name(self.owner_id, clean) is not None:
            return None
        person = self.people.add(
            Person(
                owner_id=self.owner_id,
                name=clean,
                name_key=clean.lower(),
                headline=headline.strip(),
                skills_csv=skills_to_csv(clean_skills(skills)),
            )
        )
        return to_summary_dto(person)

    def list_people(self) -> list[PersonSummaryDto]:
        return to_summary_dtos(self.people.list_for_owner(self.owner_id))

    def get_person(self, person_id: str) -> PersonViewDto | None:
        person = self.find(person_id)
        if person is None:
            return None
        return to_view_dto(person, self.neighbours(person))

    def remove_person(self, person_id: str) -> bool:
        person = self.find(person_id)
        if person is None:
            return False
        self.connections.remove_all_for(person.id)
        self.posts.remove_all_for(person.id)
        self.db.expire(person, ["posts"])
        self.people.delete(person)
        return True

    def connect(self, a_id: str, b_id: str) -> bool:
        a, b = self.find(a_id), self.find(b_id)
        if a is None or b is None or a.id == b.id:
            return False
        if self.connections.find(a.id, b.id) is not None:
            return False
        self.connections.create(a.id, b.id)
        return True

    def disconnect(self, a_id: str, b_id: str) -> bool:
        a, b = self.find(a_id), self.find(b_id)
        if a is None or b is None:
            return False
        row = self.connections.find(a.id, b.id)
        if row is None:
            return False
        self.connections.delete(row)
        return True

    def set_job(self, person_id: str, company: str, title: str) -> bool:
        person = self.find(person_id)
        name = company.strip()
        if person is None or not name:
            return False
        target = self.companies.get_or_create(self.owner_id, name)
        self.employments.replace(person.id, target.id, title.strip())
        self.db.expire(person, ["employment"])
        return True
