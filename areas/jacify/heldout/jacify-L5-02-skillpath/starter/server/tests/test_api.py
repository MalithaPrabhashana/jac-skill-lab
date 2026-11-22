from tests.conftest import add, auth, need


def test_requires_login(client):
    assert client.get("/api/topics").status_code == 401
    assert client.get("/api/ready").status_code == 401
    assert client.post("/api/ai/ask", json={"question": "x"}).status_code == 401


def test_topics_tags_progress_and_resources(client):
    h = auth(client, "alice")
    alg = add(client, h, "  Algebra ", " Symbols ", 10, [" Math", "math", "", "Basics "])
    add(client, h, "calculus", "", 20, ["math"])
    assert client.post("/api/topics", json={"name": " ALGEBRA ", "summary": "", "hours": 1, "tags": []},
                       headers=h).status_code == 409
    assert client.post("/api/topics", json={"name": "Neg", "summary": "", "hours": -1, "tags": []},
                       headers=h).status_code == 409
    assert [t["name"] for t in client.get("/api/topics", headers=h).json()] == ["Algebra", "calculus"]

    view = client.get(f"/api/topics/{alg}", headers=h).json()
    assert view["summary"] == "Symbols" and view["hours"] == 10
    assert view["tags"] == ["basics", "math"] and view["learned"] is False

    assert client.put(f"/api/topics/{alg}/learned", json={"learned": True}, headers=h).status_code == 200
    assert client.get(f"/api/topics/{alg}", headers=h).json()["learned"] is True
    assert client.put("/api/topics/999/learned", json={"learned": True}, headers=h).status_code == 404

    assert client.post(f"/api/topics/{alg}/resources", json={"title": " Book ", "url": " http://b "},
                       headers=h).status_code == 200
    assert client.post(f"/api/topics/{alg}/resources", json={"title": "", "url": "x"}, headers=h).status_code == 400
    client.post(f"/api/topics/{alg}/resources", json={"title": "Video", "url": "http://v"}, headers=h)
    assert client.get(f"/api/topics/{alg}", headers=h).json()["resources"] == [
        {"title": "Book", "url": "http://b"},
        {"title": "Video", "url": "http://v"},
    ]
    assert [t["name"] for t in client.get("/api/tags/MATH/topics", headers=h).json()] == ["Algebra", "calculus"]

    assert client.delete(f"/api/topics/{alg}", headers=h).status_code == 204
    assert client.get(f"/api/topics/{alg}", headers=h).status_code == 404
    assert client.delete(f"/api/topics/{alg}", headers=h).status_code == 404
    assert [t["name"] for t in client.get("/api/tags/math/topics", headers=h).json()] == ["calculus"]


def test_plan_and_ask(client, ai):
    h = auth(client, "plan-user")
    alg = add(client, h, "Algebra", "Symbols", 10)
    calc = add(client, h, "Calculus", "Change", 20)
    need(client, h, calc, alg)
    plan = client.post(f"/api/topics/{calc}/plan", headers=h).json()
    assert plan == {"sessions": ["Demo session."], "hours": 3}
    assert ai.calls[-1][1]["still_to_learn"] == ["Algebra"]
    assert ai.calls[-1][1]["topic"] == {"name": "Calculus", "summary": "Change", "hours": 20}
    calls = len(ai.calls)
    assert client.post("/api/topics/999/plan", headers=h).json() is None
    assert len(ai.calls) == calls
    ai.plan_answer = None
    assert client.post(f"/api/topics/{calc}/plan", headers=h).json() is None
    assert client.post("/api/ai/ask", json={"question": "what next?"}, headers=h).json() == {"answer": "A demo answer."}


def test_internal_needs_first(client):
    h = auth(client, "tool-user")
    ml = add(client, h, "Machine Learning")
    for name in ("Statistics", "calculus"):
        need(client, h, ml, add(client, h, name))
    me = client.get("/api/auth/me", headers=h).json()["id"]
    resp = client.get("/internal/topics/needs-first", params={"topic": " machine LEARNING "},
                      headers={"X-Internal-Token": "internal-dev-token", "X-Owner-Id": me})
    assert resp.json() == {"names": ["calculus", "Statistics"]}
    assert client.get("/internal/topics/needs-first", params={"topic": "x"}).status_code == 403


def test_users_are_isolated(client):
    a = auth(client, "iso-a")
    secret = add(client, a, "Secret")
    b = auth(client, "iso-b")
    assert client.get("/api/topics", headers=b).json() == []
    assert client.get(f"/api/topics/{secret}", headers=b).status_code == 404
    mine = add(client, b, "Mine")
    assert need(client, b, mine, secret) == 409
    assert client.get(f"/api/topics/{secret}/study-order", headers=b).json() == []
    assert client.post("/api/auth/login", json={"username": "iso-a", "password": "wrong"}).status_code == 401
    assert client.post("/api/auth/signup", json={"username": "iso-a", "password": "x"}).status_code == 409
