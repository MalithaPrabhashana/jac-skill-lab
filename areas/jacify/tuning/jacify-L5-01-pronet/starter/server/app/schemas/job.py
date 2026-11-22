from pydantic import BaseModel


class JobCreateDto(BaseModel):
    title: str = ""
    company: str = ""
    description: str = ""


class JobSummaryDto(BaseModel):
    id: str
    title: str


class JobViewDto(BaseModel):
    id: str
    title: str
    company: str
    description: str
