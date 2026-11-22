from pydantic import BaseModel, Field


class TopicCreateDto(BaseModel):
    name: str = ""
    summary: str = ""
    hours: int = 0
    tags: list[str] = Field(default_factory=list)


class TopicSummaryDto(BaseModel):
    id: str
    name: str
    learned: bool = False


class ResourceDto(BaseModel):
    title: str
    url: str


class TopicViewDto(BaseModel):
    id: str
    name: str
    summary: str
    hours: int
    tags: list[str] = Field(default_factory=list)
    learned: bool = False
    requires: list[TopicSummaryDto] = Field(default_factory=list)
    unlocks: list[TopicSummaryDto] = Field(default_factory=list)
    resources: list[ResourceDto] = Field(default_factory=list)


class ResourceCreateDto(BaseModel):
    title: str = ""
    url: str = ""


class LearnedDto(BaseModel):
    learned: bool


class OkDto(BaseModel):
    ok: bool
