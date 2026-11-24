from pydantic import BaseModel, Field


class PersonCreateDto(BaseModel):
    name: str = ""
    headline: str = ""
    skills: list[str] = Field(default_factory=list)


class PersonSummaryDto(BaseModel):
    id: str
    name: str


class PersonViewDto(BaseModel):
    id: str
    name: str
    headline: str
    skills: list[str]
    company: str = ""
    title: str = ""
    connections: list[PersonSummaryDto] = Field(default_factory=list)


class ConnectDto(BaseModel):
    target_id: str


class JobAssignmentDto(BaseModel):
    company: str = ""
    title: str = ""


class DegreeDto(BaseModel):
    degree: int


class OkDto(BaseModel):
    ok: bool
