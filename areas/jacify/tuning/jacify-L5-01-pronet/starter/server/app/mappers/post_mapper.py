from app.models import Post
from app.schemas.post import PostViewDto


def to_post_dto(post: Post) -> PostViewDto:
    return PostViewDto(author=post.author.name, text=post.text)


def to_post_dtos(posts: list[Post]) -> list[PostViewDto]:
    return [to_post_dto(p) for p in posts]
