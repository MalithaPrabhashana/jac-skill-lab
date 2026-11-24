from pydantic import BaseModel


class PostCreateDto(BaseModel):
    text: str = ""


class PostViewDto(BaseModel):
    author: str
    text: str
