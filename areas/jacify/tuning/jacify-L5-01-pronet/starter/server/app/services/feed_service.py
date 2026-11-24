from sqlalchemy.orm import Session

from app.mappers.person_mapper import parse_id
from app.mappers.post_mapper import to_post_dtos
from app.repositories.connection_repository import ConnectionRepository
from app.repositories.person_repository import PersonRepository
from app.repositories.post_repository import PostRepository
from app.schemas.post import PostViewDto


class FeedService:
    def __init__(self, db: Session, owner_id: int) -> None:
        self.owner_id = owner_id
        self.people = PersonRepository(db)
        self.connections = ConnectionRepository(db)
        self.posts = PostRepository(db)

    def add_post(self, person_id: str, text: str) -> bool:
        person = self.people.for_owner(self.owner_id, parse_id(person_id))
        clean = text.strip()
        if person is None or not clean:
            return False
        self.posts.create(person.id, clean)
        return True

    def feed(self, person_id: str) -> list[PostViewDto]:
        person = self.people.for_owner(self.owner_id, parse_id(person_id))
        if person is None:
            return []
        friends = self.connections.neighbour_ids(person.id)
        return to_post_dtos(self.posts.by_authors_newest_first(friends))
