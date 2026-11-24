from sqlalchemy import delete, select

from app.models import Tag, TopicTag
from app.repositories.base import BaseRepository


class TagRepository(BaseRepository[Tag]):
    model = Tag

    def get_or_create(self, owner_id: int, name: str) -> Tag:
        stmt = select(Tag).where(Tag.owner_id == owner_id, Tag.name == name)
        tag = self.db.scalars(stmt).first()
        return tag if tag is not None else self.add(Tag(owner_id=owner_id, name=name))

    def by_name(self, owner_id: int, name: str) -> Tag | None:
        return self.db.scalars(select(Tag).where(Tag.owner_id == owner_id, Tag.name == name)).first()

    def attach(self, topic_id: int, tag_id: int) -> None:
        self.db.add(TopicTag(topic_id=topic_id, tag_id=tag_id))
        self.db.flush()

    def names_for(self, topic_id: int) -> list[str]:
        stmt = select(Tag.name).join(TopicTag, TopicTag.tag_id == Tag.id).where(TopicTag.topic_id == topic_id)
        return sorted(self.db.scalars(stmt))

    def tag_ids_for(self, topic_id: int) -> set[int]:
        return set(self.db.scalars(select(TopicTag.tag_id).where(TopicTag.topic_id == topic_id)))

    def topic_ids_with(self, tag_ids: set[int]) -> list[tuple[int, int]]:
        """(topic_id, tag_id) pairs for every topic carrying one of these tags."""
        if not tag_ids:
            return []
        stmt = select(TopicTag.topic_id, TopicTag.tag_id).where(TopicTag.tag_id.in_(list(tag_ids)))
        return [(row[0], row[1]) for row in self.db.execute(stmt)]

    def detach_all(self, topic_id: int) -> None:
        self.db.execute(delete(TopicTag).where(TopicTag.topic_id == topic_id))
        self.db.flush()
