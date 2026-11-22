"""Questions about the shape of the network: colleagues, suggestions, degrees, skills."""

from collections import deque

from sqlalchemy.orm import Session

from app.mappers.person_mapper import parse_id
from app.repositories.company_repository import EmploymentRepository
from app.repositories.connection_repository import ConnectionRepository
from app.repositories.person_repository import PersonRepository


class NetworkService:
    def __init__(self, db: Session, owner_id: int) -> None:
        self.owner_id = owner_id
        self.people = PersonRepository(db)
        self.connections = ConnectionRepository(db)
        self.employments = EmploymentRepository(db)

    def colleagues(self, person_id: str) -> list[str]:
        person = self.people.for_owner(self.owner_id, parse_id(person_id))
        if person is None:
            return []
        job = self.employments.for_person(person.id)
        if job is None:
            return []
        others = [e.person for e in self.employments.at_company(job.company_id) if e.person_id != person.id]
        return [p.name for p in sorted(others, key=lambda p: p.name.lower())]

    def suggestions(self, person_id: str) -> list[str]:
        person = self.people.for_owner(self.owner_id, parse_id(person_id))
        if person is None:
            return []
        mine = set(self.connections.neighbour_ids(person.id))
        mutual: dict[int, int] = {}
        for friend in mine:
            for other in self.connections.neighbour_ids(friend):
                if other == person.id or other in mine:
                    continue
                mutual[other] = mutual.get(other, 0) + 1
        names = {p.id: p.name for p in self.people.many(list(mutual))}
        ranked = sorted(mutual, key=lambda pid: (-mutual[pid], names[pid].lower(), names[pid]))
        return [names[pid] for pid in ranked]

    def degree(self, a_id: str, b_id: str) -> int:
        a = self.people.for_owner(self.owner_id, parse_id(a_id))
        b = self.people.for_owner(self.owner_id, parse_id(b_id))
        if a is None or b is None:
            return -1
        dist = {a.id: 0}
        queue = deque([a.id])
        while queue:
            current = queue.popleft()
            if current == b.id:
                return dist[current]
            for nxt in self.connections.neighbour_ids(current):
                if nxt not in dist:
                    dist[nxt] = dist[current] + 1
                    queue.append(nxt)
        return -1

    def search_people(self, skill: str) -> list[str]:
        key = skill.strip().lower()
        people = self.people.list_for_owner(self.owner_id)
        return [p.name for p in sorted(people, key=lambda p: p.name.lower()) if key in p.skills]
