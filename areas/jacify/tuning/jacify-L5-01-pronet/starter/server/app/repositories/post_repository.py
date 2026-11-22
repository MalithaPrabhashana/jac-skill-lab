from sqlalchemy import delete, select

from app.models import Post
from app.repositories.base import BaseRepository


class PostRepository(BaseRepository[Post]):
    model = Post

    def create(self, author_id: int, text: str) -> Post:
        return self.add(Post(author_id=author_id, text=text))

    def by_authors_newest_first(self, author_ids: list[int]) -> list[Post]:
        if not author_ids:
            return []
        stmt = select(Post).where(Post.author_id.in_(author_ids)).order_by(Post.id.desc())
        return list(self.db.scalars(stmt))

    def remove_all_for(self, author_id: int) -> None:
        self.db.execute(delete(Post).where(Post.author_id == author_id))
