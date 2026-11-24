"""Questions about the prerequisite graph: what comes first, in what order, what is related."""

from collections import deque

from sqlalchemy.orm import Session

from app.config import get_settings
from app.mappers.topic_mapper import parse_id, to_summary_dtos
from app.models import Topic
from app.repositories.prerequisite_repository import PrerequisiteRepository
from app.repositories.tag_repository import TagRepository
from app.repositories.topic_repository import TopicRepository
from app.schemas.topic import TopicSummaryDto


class PathService:
    def __init__(self, db: Session, owner_id: int) -> None:
        self.owner_id = owner_id
        self.topics = TopicRepository(db)
        self.links = PrerequisiteRepository(db)
        self.tags = TagRepository(db)

    def find(self, topic_id: str) -> Topic | None:
        return self.topics.for_owner(self.owner_id, parse_id(topic_id))

    def _needed(self, start: int, depth: int) -> dict[int, int]:
        """Every topic `start` needs within `depth` steps, with the step it was first reached at."""
        seen: dict[int, int] = {start: 0}
        queue = deque([start])
        while queue:
            current = queue.popleft()
            if seen[current] >= depth:
                continue
            for nxt in self.links.requires_ids(current):
                if nxt not in seen:
                    seen[nxt] = seen[current] + 1
                    queue.append(nxt)
        del seen[start]
        return seen

    def add_prerequisite(self, topic_id: str, requires_id: str) -> bool:
        topic, first = self.find(topic_id), self.find(requires_id)
        if topic is None or first is None or topic.id == first.id:
            return False
        if self.links.find(topic.id, first.id) is not None:
            return False
        # A loop: the topic it would need already needs it, directly or through others.
        if topic.id in self._needed(first.id, get_settings().max_depth):
            return False
        self.links.create(topic.id, first.id)
        return True

    def remove_prerequisite(self, topic_id: str, requires_id: str) -> bool:
        topic, first = self.find(topic_id), self.find(requires_id)
        if topic is None or first is None:
            return False
        row = self.links.find(topic.id, first.id)
        if row is None:
            return False
        self.links.delete(row)
        return True

    def prerequisites(self, topic_id: str, depth: int) -> list[str]:
        topic = self.find(topic_id)
        if topic is None or depth < 1:
            return []
        found = self.topics.many(set(self._needed(topic.id, min(depth, get_settings().max_depth))))
        return [t.name for t in sorted(found, key=lambda t: t.name.lower())]

    def study_order(self, topic_id: str) -> list[str]:
        topic = self.find(topic_id)
        if topic is None:
            return []
        ids = set(self._needed(topic.id, get_settings().max_depth)) | {topic.id}
        todo = {t.id: t for t in self.topics.many(ids) if not t.learned}
        waiting: dict[int, set[int]] = {tid: set() for tid in todo}
        for tid, rid in self.links.edges_for(set(todo)):
            if rid in todo:
                waiting[tid].add(rid)
        order: list[str] = []
        while waiting:
            free = [tid for tid, deps in waiting.items() if not deps]
            nxt = min(free, key=lambda tid: (todo[tid].name.lower(), todo[tid].name))
            order.append(todo[nxt].name)
            del waiting[nxt]
            for deps in waiting.values():
                deps.discard(nxt)
        return order

    def related(self, topic_id: str) -> list[str]:
        topic = self.find(topic_id)
        if topic is None:
            return []
        shared: dict[int, int] = {}
        for other, _tag in self.tags.topic_ids_with(self.tags.tag_ids_for(topic.id)):
            if other != topic.id:
                shared[other] = shared.get(other, 0) + 1
        names = {t.id: t.name for t in self.topics.many(set(shared))}
        ranked = sorted(shared, key=lambda tid: (-shared[tid], names[tid].lower(), names[tid]))
        return [names[tid] for tid in ranked]

    def ready(self) -> list[TopicSummaryDto]:
        topics = self.topics.list_for_owner(self.owner_id)
        learned = {t.id for t in topics if t.learned}
        out = [
            t for t in topics
            if not t.learned and all(r in learned for r in self.links.requires_ids(t.id))
        ]
        return to_summary_dtos(out)

    def needs_first(self, topic: str) -> list[str]:
        row = self.topics.by_name(self.owner_id, topic)
        if row is None:
            return []
        found = self.topics.many(self.links.requires_ids(row.id))
        return [t.name for t in sorted(found, key=lambda t: t.name.lower())]
