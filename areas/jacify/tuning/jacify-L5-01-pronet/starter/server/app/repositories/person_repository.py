from sqlalchemy import select

from app.models import Person
from app.repositories.base import BaseRepository


class PersonRepository(BaseRepository[Person]):
    model = Person

    def for_owner(self, owner_id: int, person_id: int | None) -> Person | None:
        if person_id is None:
            return None
        person = self.get(person_id)
        return person if person is not None and person.owner_id == owner_id else None

    def by_name(self, owner_id: int, name: str) -> Person | None:
        stmt = select(Person).where(Person.owner_id == owner_id, Person.name_key == name.lower())
        return self.db.scalars(stmt).first()

    def list_for_owner(self, owner_id: int) -> list[Person]:
        return list(self.db.scalars(select(Person).where(Person.owner_id == owner_id)))

    def many(self, ids: list[int]) -> list[Person]:
        if not ids:
            return []
        return list(self.db.scalars(select(Person).where(Person.id.in_(ids))))
