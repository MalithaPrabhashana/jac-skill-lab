from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.db import get_db
from app.models import User
from app.schemas.auth import CredentialsIn, TokenOut, UserOut
from app.services.auth_service import AuthService

router = APIRouter(prefix="/api/auth", tags=["auth"])


@router.post("/signup", response_model=TokenOut, status_code=status.HTTP_201_CREATED)
def sign_up(body: CredentialsIn, db: Session = Depends(get_db)) -> TokenOut:
    return TokenOut(access_token=AuthService(db).sign_up(body.username, body.password))


@router.post("/login", response_model=TokenOut)
def log_in(body: CredentialsIn, db: Session = Depends(get_db)) -> TokenOut:
    return TokenOut(access_token=AuthService(db).log_in(body.username, body.password))


@router.get("/me", response_model=UserOut)
def me(user: User = Depends(get_current_user)) -> UserOut:
    return UserOut(id=str(user.id), username=user.username)
