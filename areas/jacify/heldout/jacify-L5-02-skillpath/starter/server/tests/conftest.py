import os

os.environ["SKILLPATH_DATABASE_URL"] = "sqlite://"

import pytest  # noqa: E402
from fastapi.testclient import TestClient  # noqa: E402

from app.clients.ai_client import UnparseableAnswer, get_ai_client  # noqa: E402
from app.main import app  # noqa: E402


class FakeAiClient:
    """Stands in for the AI service: records calls, replays canned answers."""

    def __init__(self) -> None:
        self.calls: list[tuple[str, object]] = []
        self.plan_answer: dict | None = {"sessions": ["Demo session."], "hours": 3}

    def plan(self, payload: dict, owner_id: int) -> dict:
        self.calls.append(("plan", payload))
        if self.plan_answer is None:
            raise UnparseableAnswer("bad")
        return self.plan_answer

    def ask(self, question: str, owner_id: int) -> str:
        self.calls.append(("ask", question))
        return "A demo answer."


@pytest.fixture
def ai() -> FakeAiClient:
    return FakeAiClient()


@pytest.fixture
def client(ai: FakeAiClient):
    app.dependency_overrides[get_ai_client] = lambda: ai
    with TestClient(app) as c:
        yield c
    app.dependency_overrides.clear()


def auth(client: TestClient, username: str, password: str = "pass-word-123", signup: bool = True) -> dict:
    resp = client.post(f"/api/auth/{'signup' if signup else 'login'}", json={"username": username, "password": password})
    assert resp.status_code in (200, 201), resp.text
    return {"Authorization": f"Bearer {resp.json()['access_token']}"}


def add(client: TestClient, h: dict, name: str, summary: str = "", hours: int = 1, tags=()) -> str:
    body = {"name": name, "summary": summary, "hours": hours, "tags": list(tags)}
    resp = client.post("/api/topics", json=body, headers=h)
    assert resp.status_code == 201, resp.text
    return resp.json()["id"]


def need(client: TestClient, h: dict, topic: str, first: str) -> int:
    return client.post(f"/api/topics/{topic}/prerequisites", json={"requires_id": first}, headers=h).status_code
