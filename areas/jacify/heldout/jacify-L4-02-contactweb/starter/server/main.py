"""HTTP API for the contact-web app. Run: uvicorn main:app --port 8001"""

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


class PersonIn(BaseModel):
    name: str
    about: str = ""


class ConnectIn(BaseModel):
    other_id: str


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
    auth.logout(auth.bearer(authorization))
    return {"ok": True}


@app.get("/api/people")
def list_people(user: int = Depends(auth.current_user)) -> list[store.PersonSummary]:
    return store.list_people(user)


@app.post("/api/people")
def add_person(p: PersonIn, user: int = Depends(auth.current_user)) -> Optional[store.PersonSummary]:
    return store.add_person(user, p.name, p.about)


@app.get("/api/people/{person_id}")
def get_person(person_id: str, user: int = Depends(auth.current_user)) -> Optional[store.PersonView]:
    return store.get_person(user, person_id)


@app.delete("/api/people/{person_id}")
def remove_person(person_id: str, user: int = Depends(auth.current_user)) -> bool:
    return store.remove_person(user, person_id)


@app.post("/api/people/{person_id}/connections")
def connect(person_id: str, body: ConnectIn, user: int = Depends(auth.current_user)) -> bool:
    return store.connect(user, person_id, body.other_id)


@app.delete("/api/people/{person_id}/connections/{other_id}")
def disconnect(person_id: str, other_id: str, user: int = Depends(auth.current_user)) -> bool:
    return store.disconnect(user, person_id, other_id)


@app.get("/api/people/{person_id}/suggestions")
def suggestions(person_id: str, user: int = Depends(auth.current_user)) -> list[store.Suggestion]:
    return store.suggestions(user, person_id)


@app.get("/api/people/{person_id}/path/{to_id}")
def intro_path(person_id: str, to_id: str, user: int = Depends(auth.current_user)) -> list[str]:
    return store.intro_path(user, person_id, to_id)


@app.post("/api/people/{person_id}/brief")
def person_brief(person_id: str, user: int = Depends(auth.current_user)) -> Optional[ai.Brief]:
    return ai.person_brief(user, person_id)


@app.post("/api/ask")
def ask(q: QuestionIn, user: int = Depends(auth.current_user)) -> dict:
    return {"answer": ai.ask(user, q.question)}
