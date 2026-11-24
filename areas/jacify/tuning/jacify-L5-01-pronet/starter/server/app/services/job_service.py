from sqlalchemy.orm import Session

from app.mappers.job_mapper import to_job_summary_dto, to_job_view_dto
from app.mappers.person_mapper import parse_id
from app.models import Job
from app.repositories.job_repository import JobRepository
from app.schemas.job import JobSummaryDto, JobViewDto


class JobService:
    def __init__(self, db: Session, owner_id: int) -> None:
        self.owner_id = owner_id
        self.jobs = JobRepository(db)

    def find(self, job_id: str) -> Job | None:
        return self.jobs.for_owner(self.owner_id, parse_id(job_id))

    def add_job(self, title: str, company: str, description: str) -> JobSummaryDto | None:
        t, c = title.strip(), company.strip()
        if not t or not c:
            return None
        job = self.jobs.add(Job(owner_id=self.owner_id, title=t, company=c, description=description.strip()))
        return to_job_summary_dto(job)

    def list_jobs(self) -> list[JobSummaryDto]:
        jobs = sorted(self.jobs.list_for_owner(self.owner_id), key=lambda j: j.title.lower())
        return [to_job_summary_dto(j) for j in jobs]

    def get_job(self, job_id: str) -> JobViewDto | None:
        job = self.find(job_id)
        return None if job is None else to_job_view_dto(job)
