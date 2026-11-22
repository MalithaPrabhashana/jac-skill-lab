from app.models import Resource
from app.schemas.topic import ResourceDto


def to_resource_dto(resource: Resource) -> ResourceDto:
    return ResourceDto(title=resource.title, url=resource.url)


def to_resource_dtos(resources: list[Resource]) -> list[ResourceDto]:
    return [to_resource_dto(r) for r in sorted(resources, key=lambda r: r.position)]
