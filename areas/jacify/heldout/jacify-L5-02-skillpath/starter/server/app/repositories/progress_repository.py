from app.models import Progress
from app.repositories.base import BaseRepository


class ProgressRepository(BaseRepository[Progress]):
    model = Progress

    def mark(self, topic_id: int) -> None:
        if self.get(topic_id) is None:
            self.add(Progress(topic_id=topic_id))

    def unmark(self, topic_id: int) -> None:
        row = self.get(topic_id)
        if row is not None:
            self.delete(row)
