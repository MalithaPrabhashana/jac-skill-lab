from sqlalchemy import select

from app.models import Job
from app.repositories.base import BaseRepository


class JobRepository(BaseRepository[Job]):
    model = Job

    def for_owner(self, owner_id: int, job_id: int | None) -> Job | None:
        if job_id is None:
            return None
        job = self.get(job_id)
        return job if job is not None and job.owner_id == owner_id else None

    def list_for_owner(self, owner_id: int) -> list[Job]:
        return list(self.db.scalars(select(Job).where(Job.owner_id == owner_id)))
