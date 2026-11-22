"""Request dependencies: the database session, the logged-in user and the services."""

from fastapi import Depends, Header, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from app.clients.ai_client import AiClient, get_ai_client
from app.config import get_settings
from app.db import get_db
from app.models import User
from app.repositories.user_repository import UserRepository
from app.security import TokenError, decode_access_token
from app.services.ai_service import AiService
from app.services.feed_service import FeedService
from app.services.job_service import JobService
from app.services.network_service import NetworkService
from app.services.person_service import PersonService

bearer = HTTPBearer(auto_error=False)


def get_current_user(
    creds: HTTPAuthorizationCredentials | None = Depends(bearer),
    db: Session = Depends(get_db),
) -> User:
    if creds is None or creds.scheme.lower() != "bearer":
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "not logged in")
    try:
        user_id = decode_access_token(creds.credentials)
    except TokenError:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "invalid token") from None
    user = UserRepository(db).get(user_id)
    if user is None:
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "unknown user")
    return user


def internal_owner(
    x_internal_token: str = Header(default=""),
    x_owner_id: str = Header(default=""),
) -> int:
    """For calls from the AI service: a shared token plus the owner the call acts for."""
    if x_internal_token != get_settings().internal_token or not x_owner_id.isdigit():
        raise HTTPException(status.HTTP_403_FORBIDDEN, "internal only")
    return int(x_owner_id)


def person_service(user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> PersonService:
    return PersonService(db, user.id)


def network_service(user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> NetworkService:
    return NetworkService(db, user.id)


def feed_service(user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> FeedService:
    return FeedService(db, user.id)


def job_service(user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> JobService:
    return JobService(db, user.id)


def ai_service(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    client: AiClient = Depends(get_ai_client),
) -> AiService:
    return AiService(db, user.id, client)
