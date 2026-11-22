"""Topics, their tags, progress and resources for one owner."""

from sqlalchemy.orm import Session

from app.mappers.topic_mapper import clean_tags, parse_id, to_summary_dto, to_summary_dtos, to_view_dto
from app.models import Topic
from app.repositories.prerequisite_repository import PrerequisiteRepository
from app.repositories.progress_repository import ProgressRepository
from app.repositories.resource_repository import ResourceRepository
from app.repositories.tag_repository import TagRepository
from app.repositories.topic_repository import TopicRepository
from app.schemas.topic import TopicSummaryDto, TopicViewDto


class TopicService:
    def __init__(self, db: Session, owner_id: int) -> None:
        self.db = db
        self.owner_id = owner_id
        self.topics = TopicRepository(db)
        self.prerequisites = PrerequisiteRepository(db)
        self.tags = TagRepository(db)
        self.progress = ProgressRepository(db)
        self.resources = ResourceRepository(db)

    def find(self, topic_id: str) -> Topic | None:
        return self.topics.for_owner(self.owner_id, parse_id(topic_id))

    def add_topic(self, name: str, summary: str, hours: int, tags: list[str]) -> TopicSummaryDto | None:
        clean = name.strip()
        if not clean or hours < 0 or self.topics.by_name(self.owner_id, clean) is not None:
            return None
        topic = self.topics.add(
            Topic(
                owner_id=self.owner_id,
                name=clean,
                name_key=clean.lower(),
                summary=summary.strip(),
                hours=hours,
            )
        )
        for tag in clean_tags(tags):
            self.tags.attach(topic.id, self.tags.get_or_create(self.owner_id, tag).id)
        return to_summary_dto(topic)

    def list_topics(self) -> list[TopicSummaryDto]:
        return to_summary_dtos(self.topics.list_for_owner(self.owner_id))

    def get_topic(self, topic_id: str) -> TopicViewDto | None:
        topic = self.find(topic_id)
        if topic is None:
            return None
        return to_view_dto(
            topic,
            self.tags.names_for(topic.id),
            self.topics.many(self.prerequisites.requires_ids(topic.id)),
            self.topics.many(self.prerequisites.unlocks_ids(topic.id)),
        )

    def remove_topic(self, topic_id: str) -> bool:
        topic = self.find(topic_id)
        if topic is None:
            return False
        self.prerequisites.remove_all_for(topic.id)
        self.tags.detach_all(topic.id)
        self.topics.delete(topic)
        return True

    def set_learned(self, topic_id: str, learned: bool) -> bool:
        topic = self.find(topic_id)
        if topic is None:
            return False
        if learned:
            self.progress.mark(topic.id)
        else:
            self.progress.unmark(topic.id)
        self.db.expire(topic, ["progress"])
        return True

    def add_resource(self, topic_id: str, title: str, url: str) -> bool:
        topic = self.find(topic_id)
        t, u = title.strip(), url.strip()
        if topic is None or not t or not u:
            return False
        self.resources.create(topic.id, t, u)
        self.db.expire(topic, ["resources"])
        return True

    def tagged(self, tag: str) -> list[TopicSummaryDto]:
        row = self.tags.by_name(self.owner_id, tag.strip().lower())
        if row is None:
            return []
        ids = [topic_id for topic_id, _ in self.tags.topic_ids_with({row.id})]
        return to_summary_dtos(self.topics.many(ids))
