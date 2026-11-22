from pydantic import BaseModel, Field


class PlanDto(BaseModel):
    sessions: list[str] = Field(default_factory=list)
    hours: int


class AskRequestDto(BaseModel):
    question: str = ""


class AskResponseDto(BaseModel):
    answer: str


class NeedsFirstResultDto(BaseModel):
    names: list[str]
