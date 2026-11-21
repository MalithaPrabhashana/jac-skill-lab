"""Username and password accounts with bearer tokens."""

import hashlib
import secrets
from typing import Optional

from fastapi import Header, HTTPException

from db import execute, query


def _hash(password: str, salt: str) -> str:
    return hashlib.sha256((salt + password).encode()).hexdigest()


def _new_token(user_id: int) -> str:
    token = secrets.token_hex(24)
    execute("INSERT INTO tokens (token, user_id) VALUES (?, ?)", (token, user_id))
    return token


def signup(username: str, password: str) -> Optional[str]:
    if query("SELECT 1 FROM users WHERE username = ?", (username,)):
        return None
    salt = secrets.token_hex(8)
    user_id, _ = execute(
        "INSERT INTO users (username, password_hash, salt) VALUES (?, ?, ?)",
        (username, _hash(password, salt), salt),
    )
    return _new_token(user_id)


def login(username: str, password: str) -> Optional[str]:
    rows = query("SELECT id, password_hash, salt FROM users WHERE username = ?", (username,))
    if not rows or rows[0]["password_hash"] != _hash(password, rows[0]["salt"]):
        return None
    return _new_token(rows[0]["id"])


def logout(token: str) -> None:
    execute("DELETE FROM tokens WHERE token = ?", (token,))


def current_user(authorization: str = Header(default="")) -> int:
    """FastAPI dependency: the user id for the request's bearer token, or 401."""
    token = authorization.removeprefix("Bearer ").strip()
    rows = query("SELECT user_id FROM tokens WHERE token = ?", (token,)) if token else []
    if not rows:
        raise HTTPException(status_code=401, detail="not logged in")
    return rows[0]["user_id"]
