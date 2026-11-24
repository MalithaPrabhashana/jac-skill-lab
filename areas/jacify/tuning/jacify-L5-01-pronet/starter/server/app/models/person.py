from sqlalchemy import ForeignKey, Integer, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db import Base


class Person(Base):
    __tablename__ = "people"
    __table_args__ = (UniqueConstraint("owner_id", "name_key", name="uq_people_owner_name"),)

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    owner_id: Mapped[int] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    # Lowercased name, so the unique constraint ignores case.
    name_key: Mapped[str] = mapped_column(String(200), nullable=False)
    headline: Mapped[str] = mapped_column(String(300), default="")
    # Comma-separated, already trimmed, lowercased and deduplicated.
    skills_csv: Mapped[str] = mapped_column(Text, default="")

    employment = relationship("Employment", uselist=False, back_populates="person", cascade="all, delete-orphan")
    posts = relationship("Post", back_populates="author", cascade="all, delete-orphan")

    @property
    def skills(self) -> list[str]:
        return [s for s in self.skills_csv.split(",") if s] if self.skills_csv else []


class Connection(Base):
    """One row per connection; it counts both ways."""

    __tablename__ = "connections"

    from_id: Mapped[int] = mapped_column(ForeignKey("people.id", ondelete="CASCADE"), primary_key=True)
    to_id: Mapped[int] = mapped_column(ForeignKey("people.id", ondelete="CASCADE"), primary_key=True)
