from sqlalchemy import delete, or_, select

from app.models import Prerequisite
from app.repositories.base import BaseRepository


class PrerequisiteRepository(BaseRepository[Prerequisite]):
    model = Prerequisite

    def find(self, topic_id: int, requires_id: int) -> Prerequisite | None:
        stmt = select(Prerequisite).where(Prerequisite.topic_id == topic_id, Prerequisite.requires_id == requires_id)
        return self.db.scalars(stmt).first()

    def create(self, topic_id: int, requires_id: int) -> Prerequisite:
        return self.add(Prerequisite(topic_id=topic_id, requires_id=requires_id))

    def requires_ids(self, topic_id: int) -> list[int]:
        """What topic_id needs first (one step)."""
        stmt = select(Prerequisite.requires_id).where(Prerequisite.topic_id == topic_id)
        return list(self.db.scalars(stmt))

    def unlocks_ids(self, topic_id: int) -> list[int]:
        """The topics that need topic_id first (one step)."""
        stmt = select(Prerequisite.topic_id).where(Prerequisite.requires_id == topic_id)
        return list(self.db.scalars(stmt))

    def edges_for(self, topic_ids: list[int] | set[int]) -> list[tuple[int, int]]:
        if not topic_ids:
            return []
        stmt = select(Prerequisite.topic_id, Prerequisite.requires_id).where(
            Prerequisite.topic_id.in_(list(topic_ids))
        )
        return [(row[0], row[1]) for row in self.db.execute(stmt)]

    def remove_all_for(self, topic_id: int) -> None:
        self.db.execute(
            delete(Prerequisite).where(
                or_(Prerequisite.topic_id == topic_id, Prerequisite.requires_id == topic_id)
            )
        )
        self.db.flush()
