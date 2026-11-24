from pydantic import BaseModel


class PrerequisiteCreateDto(BaseModel):
    requires_id: str
