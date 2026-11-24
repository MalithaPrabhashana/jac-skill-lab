from sqlalchemy import select
from sqlalchemy.orm import selectinload

from app.models import Topic
from app.repositories.base import BaseRepository


class TopicRepository(BaseRepository[Topic]):
    model = Topic

    def for_owner(self, owner_id: int, topic_id: int | None) -> Topic | None:
        if topic_id is None:
            return None
        topic = self.get(topic_id)
        return topic if topic is not None and topic.owner_id == owner_id else None

    def by_name(self, owner_id: int, name: str) -> Topic | None:
        stmt = select(Topic).where(Topic.owner_id == owner_id, Topic.name_key == name.strip().lower())
        return self.db.scalars(stmt).first()

    def list_for_owner(self, owner_id: int) -> list[Topic]:
        stmt = select(Topic).where(Topic.owner_id == owner_id).options(selectinload(Topic.progress))
        return list(self.db.scalars(stmt))

    def many(self, ids: list[int] | set[int]) -> list[Topic]:
        if not ids:
            return []
        stmt = select(Topic).where(Topic.id.in_(list(ids))).options(selectinload(Topic.progress))
        return list(self.db.scalars(stmt))
