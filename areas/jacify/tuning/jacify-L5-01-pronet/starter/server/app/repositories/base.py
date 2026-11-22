"""Shared repository plumbing: every repository works on one session."""

from typing import Generic, TypeVar

from sqlalchemy.orm import Session

from app.db import Base

T = TypeVar("T", bound=Base)


class BaseRepository(Generic[T]):
    model: type[T]

    def __init__(self, db: Session) -> None:
        self.db = db

    def get(self, pk: int) -> T | None:
        return self.db.get(self.model, pk)

    def add(self, row: T) -> T:
        self.db.add(row)
        self.db.flush()
        return row

    def delete(self, row: T) -> None:
        self.db.delete(row)
        self.db.flush()
