from sqlalchemy import delete, or_, select

from app.models import Connection
from app.repositories.base import BaseRepository


class ConnectionRepository(BaseRepository[Connection]):
    model = Connection

    def neighbour_ids(self, person_id: int) -> list[int]:
        out_ids = self.db.scalars(select(Connection.to_id).where(Connection.from_id == person_id))
        in_ids = self.db.scalars(select(Connection.from_id).where(Connection.to_id == person_id))
        return list(out_ids) + list(in_ids)

    def find(self, a_id: int, b_id: int) -> Connection | None:
        """The row joining the two, whichever way it points."""
        stmt = select(Connection).where(
            or_(
                (Connection.from_id == a_id) & (Connection.to_id == b_id),
                (Connection.from_id == b_id) & (Connection.to_id == a_id),
            )
        )
        return self.db.scalars(stmt).first()

    def create(self, from_id: int, to_id: int) -> Connection:
        return self.add(Connection(from_id=from_id, to_id=to_id))

    def remove_all_for(self, person_id: int) -> None:
        self.db.execute(
            delete(Connection).where(or_(Connection.from_id == person_id, Connection.to_id == person_id))
        )
