from sqlalchemy.orm import Session

from app.models import User
from app.repositories.user_repository import UserRepository
from app.security import create_access_token, hash_password, verify_password
from app.services.errors import Conflict, Unauthorized


class AuthService:
    def __init__(self, db: Session) -> None:
        self.users = UserRepository(db)

    def sign_up(self, username: str, password: str) -> str:
        username = username.strip()
        if self.users.by_username(username) is not None:
            raise Conflict("username taken")
        user = self.users.add(User(username=username, password_hash=hash_password(password)))
        return create_access_token(user.id, user.username)

    def log_in(self, username: str, password: str) -> str:
        user = self.users.by_username(username.strip())
        if user is None or not verify_password(password, user.password_hash):
            raise Unauthorized("invalid credentials")
        return create_access_token(user.id, user.username)
