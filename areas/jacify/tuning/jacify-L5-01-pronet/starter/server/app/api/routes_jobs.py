from fastapi import APIRouter, Depends, status

from app.api.deps import ai_service, job_service
from app.schemas.ai import FitDto, FitRequestDto
from app.schemas.job import JobCreateDto, JobSummaryDto, JobViewDto
from app.services.ai_service import AiService
from app.services.errors import NotFound, ServiceError
from app.services.job_service import JobService

router = APIRouter(prefix="/api/jobs", tags=["jobs"])


@router.get("", response_model=list[JobSummaryDto])
def list_jobs(svc: JobService = Depends(job_service)) -> list[JobSummaryDto]:
    return svc.list_jobs()


@router.post("", response_model=JobSummaryDto, status_code=status.HTTP_201_CREATED)
def add_job(body: JobCreateDto, svc: JobService = Depends(job_service)) -> JobSummaryDto:
    made = svc.add_job(body.title, body.company, body.description)
    if made is None:
        raise ServiceError("title and company are required")
    return made


@router.get("/{job_id}", response_model=JobViewDto)
def get_job(job_id: str, svc: JobService = Depends(job_service)) -> JobViewDto:
    view = svc.get_job(job_id)
    if view is None:
        raise NotFound("no such job")
    return view


@router.post("/{job_id}/fit", response_model=FitDto | None)
def job_fit(job_id: str, body: FitRequestDto, svc: AiService = Depends(ai_service)) -> FitDto | None:
    # null when the job or person is unknown, or the model's answer was unusable.
    return svc.job_fit(job_id, body.person_id)
