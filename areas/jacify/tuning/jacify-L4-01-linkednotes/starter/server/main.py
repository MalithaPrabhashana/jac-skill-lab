"""HTTP API for the linked-notes app. Run: uvicorn main:app --port 8001"""

from typing import Optional

from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

import ai
import auth
import store

app = FastAPI()
app.add_middleware(
    CORSMiddleware, allow_origins=["http://localhost:5173"], allow_methods=["*"], allow_headers=["*"]
)


class Credentials(BaseModel):
    username: str
    password: str


class NoteIn(BaseModel):
    title: str
    body: str = ""


class LinkIn(BaseModel):
    to_id: str


class QuestionIn(BaseModel):
    question: str


@app.post("/api/signup")
def signup(c: Credentials) -> dict:
    token = auth.signup(c.username, c.password)
    if token is None:
        raise HTTPException(status_code=409, detail="username taken")
    return {"token": token}


@app.post("/api/login")
def login(c: Credentials) -> dict:
    token = auth.login(c.username, c.password)
    if token is None:
        raise HTTPException(status_code=401, detail="login failed")
    return {"token": token}


@app.post("/api/logout")
def logout(authorization: str = Header(default="")) -> dict:
    auth.logout(authorization.removeprefix("Bearer ").strip())
    return {"ok": True}


@app.get("/api/notes")
def list_notes(user: int = Depends(auth.current_user)) -> list[store.NoteSummary]:
    return store.list_notes(user)


@app.post("/api/notes")
def add_note(n: NoteIn, user: int = Depends(auth.current_user)) -> Optional[store.NoteSummary]:
    return store.add_note(user, n.title, n.body)


@app.get("/api/notes/{note_id}")
def get_note(note_id: str, user: int = Depends(auth.current_user)) -> Optional[store.NoteView]:
    return store.get_note(user, note_id)


@app.delete("/api/notes/{note_id}")
def delete_note(note_id: str, user: int = Depends(auth.current_user)) -> bool:
    return store.delete_note(user, note_id)


@app.post("/api/notes/{note_id}/links")
def link(note_id: str, body: LinkIn, user: int = Depends(auth.current_user)) -> bool:
    return store.link(user, note_id, body.to_id)


@app.delete("/api/notes/{note_id}/links/{to_id}")
def unlink(note_id: str, to_id: str, user: int = Depends(auth.current_user)) -> bool:
    return store.unlink(user, note_id, to_id)


@app.get("/api/notes/{note_id}/related")
def related(note_id: str, depth: int = 2, user: int = Depends(auth.current_user)) -> list[str]:
    return store.related(user, note_id, depth)


@app.post("/api/notes/{note_id}/insight")
def note_insight(note_id: str, user: int = Depends(auth.current_user)) -> Optional[ai.Insight]:
    return ai.note_insight(user, note_id)


@app.post("/api/ask")
def ask(q: QuestionIn, user: int = Depends(auth.current_user)) -> dict:
    return {"answer": ai.ask(user, q.question)}
