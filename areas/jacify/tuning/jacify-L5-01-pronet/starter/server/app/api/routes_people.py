from fastapi import APIRouter, Depends, Response, status

from app.api.deps import network_service, person_service
from app.schemas.person import (
    ConnectDto,
    DegreeDto,
    JobAssignmentDto,
    OkDto,
    PersonCreateDto,
    PersonSummaryDto,
    PersonViewDto,
)
from app.services.errors import Conflict, NotFound, ServiceError
from app.services.network_service import NetworkService
from app.services.person_service import PersonService

router = APIRouter(prefix="/api/people", tags=["people"])


@router.get("", response_model=list[PersonSummaryDto])
def list_people(svc: PersonService = Depends(person_service)) -> list[PersonSummaryDto]:
    return svc.list_people()


@router.post("", response_model=PersonSummaryDto, status_code=status.HTTP_201_CREATED)
def add_person(body: PersonCreateDto, svc: PersonService = Depends(person_service)) -> PersonSummaryDto:
    made = svc.add_person(body.name, body.headline, body.skills)
    if made is None:
        raise Conflict("blank or duplicate name")
    return made


@router.get("/{person_id}", response_model=PersonViewDto)
def get_person(person_id: str, svc: PersonService = Depends(person_service)) -> PersonViewDto:
    view = svc.get_person(person_id)
    if view is None:
        raise NotFound("no such person")
    return view


@router.delete("/{person_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_person(person_id: str, svc: PersonService = Depends(person_service)) -> Response:
    if not svc.remove_person(person_id):
        raise NotFound("no such person")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.post("/{person_id}/connections", response_model=OkDto)
def connect(person_id: str, body: ConnectDto, svc: PersonService = Depends(person_service)) -> OkDto:
    if not svc.connect(person_id, body.target_id):
        raise Conflict("cannot connect")
    return OkDto(ok=True)


@router.delete("/{person_id}/connections/{other_id}", status_code=status.HTTP_204_NO_CONTENT)
def disconnect(person_id: str, other_id: str, svc: PersonService = Depends(person_service)) -> Response:
    if not svc.disconnect(person_id, other_id):
        raise NotFound("not connected")
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.put("/{person_id}/job", response_model=OkDto)
def set_job(person_id: str, body: JobAssignmentDto, svc: PersonService = Depends(person_service)) -> OkDto:
    if not svc.set_job(person_id, body.company, body.title):
        raise ServiceError("unknown person or empty company")
    return OkDto(ok=True)


@router.get("/{person_id}/colleagues", response_model=list[str])
def colleagues(person_id: str, svc: NetworkService = Depends(network_service)) -> list[str]:
    return svc.colleagues(person_id)


@router.get("/{person_id}/suggestions", response_model=list[str])
def suggestions(person_id: str, svc: NetworkService = Depends(network_service)) -> list[str]:
    return svc.suggestions(person_id)


@router.get("/{person_id}/degree/{other_id}", response_model=DegreeDto)
def degree(person_id: str, other_id: str, svc: NetworkService = Depends(network_service)) -> DegreeDto:
    return DegreeDto(degree=svc.degree(person_id, other_id))
