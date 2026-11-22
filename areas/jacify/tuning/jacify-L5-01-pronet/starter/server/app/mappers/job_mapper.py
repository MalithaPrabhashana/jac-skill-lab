from app.models import Job
from app.schemas.job import JobSummaryDto, JobViewDto


def to_job_summary_dto(job: Job) -> JobSummaryDto:
    return JobSummaryDto(id=str(job.id), title=job.title)


def to_job_view_dto(job: Job) -> JobViewDto:
    return JobViewDto(id=str(job.id), title=job.title, company=job.company, description=job.description)


def to_fit_payload(job: Job, person) -> dict:  # noqa: ANN001
    """The body the AI service expects for /v1/fit."""
    return {
        "job": {"title": job.title, "company": job.company, "description": job.description},
        "person": {"name": person.name, "headline": person.headline, "skills": list(person.skills)},
    }
