from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db import Base


class Progress(Base):
    """A row means the topic is learned. Added in migration 0003; before that there was no progress."""

    __tablename__ = "progress"

    topic_id: Mapped[int] = mapped_column(ForeignKey("topics.id", ondelete="CASCADE"), primary_key=True)
    learned_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())

    topic = relationship("Topic", back_populates="progress")
