from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, Integer, String, Text, UniqueConstraint, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db import Base


class Topic(Base):
    __tablename__ = "topics"
    __table_args__ = (UniqueConstraint("owner_id", "name_key", name="uq_topics_owner_name"),)

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    owner_id: Mapped[int] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    # Lowercased name, so the unique constraint ignores case.
    name_key: Mapped[str] = mapped_column(String(200), nullable=False)
    summary: Mapped[str] = mapped_column(Text, default="")
    # Estimated hours to learn the topic on its own.
    hours: Mapped[int] = mapped_column(Integer, default=0)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())

    progress = relationship("Progress", uselist=False, back_populates="topic", cascade="all, delete-orphan")
    resources = relationship(
        "Resource", back_populates="topic", cascade="all, delete-orphan", order_by="Resource.position"
    )

    @property
    def learned(self) -> bool:
        return self.progress is not None


class Prerequisite(Base):
    """topic_id needs requires_id to be learned first."""

    __tablename__ = "prerequisites"

    topic_id: Mapped[int] = mapped_column(ForeignKey("topics.id", ondelete="CASCADE"), primary_key=True)
    requires_id: Mapped[int] = mapped_column(ForeignKey("topics.id", ondelete="CASCADE"), primary_key=True)
