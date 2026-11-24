from pydantic import BaseModel, Field


class FitRequestDto(BaseModel):
    person_id: str


class FitDto(BaseModel):
    score: int
    reasons: list[str] = Field(default_factory=list)


class AskRequestDto(BaseModel):
    question: str = ""


class AskResponseDto(BaseModel):
    answer: str


class SearchPeopleResultDto(BaseModel):
    names: list[str]
