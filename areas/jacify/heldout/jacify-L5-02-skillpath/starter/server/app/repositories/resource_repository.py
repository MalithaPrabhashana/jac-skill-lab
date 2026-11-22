from sqlalchemy import func, select

from app.models import Resource
from app.repositories.base import BaseRepository


class ResourceRepository(BaseRepository[Resource]):
    model = Resource

    def create(self, topic_id: int, title: str, url: str) -> Resource:
        top = self.db.scalar(select(func.max(Resource.position)).where(Resource.topic_id == topic_id))
        return self.add(Resource(topic_id=topic_id, title=title, url=url, position=(top or 0) + 1))
