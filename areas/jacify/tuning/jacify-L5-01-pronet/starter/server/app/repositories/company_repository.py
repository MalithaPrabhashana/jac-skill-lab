from sqlalchemy import select

from app.models import Company, Employment
from app.repositories.base import BaseRepository


class CompanyRepository(BaseRepository[Company]):
    model = Company

    def by_name(self, owner_id: int, name: str) -> Company | None:
        stmt = select(Company).where(Company.owner_id == owner_id, Company.name_key == name.lower())
        return self.db.scalars(stmt).first()

    def get_or_create(self, owner_id: int, name: str) -> Company:
        found = self.by_name(owner_id, name)
        if found is not None:
            return found
        return self.add(Company(owner_id=owner_id, name=name, name_key=name.lower()))


class EmploymentRepository(BaseRepository[Employment]):
    model = Employment

    def for_person(self, person_id: int) -> Employment | None:
        return self.get(person_id)

    def at_company(self, company_id: int) -> list[Employment]:
        return list(self.db.scalars(select(Employment).where(Employment.company_id == company_id)))

    def replace(self, person_id: int, company_id: int, title: str) -> Employment:
        current = self.for_person(person_id)
        if current is not None:
            self.delete(current)
        return self.add(Employment(person_id=person_id, company_id=company_id, title=title))
