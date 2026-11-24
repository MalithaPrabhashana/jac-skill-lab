from tests.conftest import auth


def add(client, h, name, headline="", skills=()):
    resp = client.post("/api/people", json={"name": name, "headline": headline, "skills": list(skills)}, headers=h)
    assert resp.status_code == 201, resp.text
    return resp.json()["id"]


def test_requires_login(client):
    assert client.get("/api/people").status_code == 401
    assert client.post("/api/ai/ask", json={"question": "x"}).status_code == 401
    assert client.get("/api/jobs").status_code == 401


def test_people_connections_jobs_and_feed(client):
    h = auth(client, "alice")
    ada = add(client, h, "  Ada ", " Analyst ", [" Math", "math", "", "Poetry "])
    bob = add(client, h, "bob", "Builder", ["jac"])
    cy = add(client, h, "Cy")
    assert client.post("/api/people", json={"name": " ADA ", "headline": "", "skills": []}, headers=h).status_code == 409
    assert [p["name"] for p in client.get("/api/people", headers=h).json()] == ["Ada", "bob", "Cy"]

    view = client.get(f"/api/people/{ada}", headers=h).json()
    assert view["headline"] == "Analyst" and view["skills"] == ["math", "poetry"]
    assert view["company"] == "" and view["title"] == ""

    assert client.post(f"/api/people/{ada}/connections", json={"target_id": bob}, headers=h).status_code == 200
    assert client.post(f"/api/people/{bob}/connections", json={"target_id": ada}, headers=h).status_code == 409
    assert client.post(f"/api/people/{bob}/connections", json={"target_id": cy}, headers=h).status_code == 200
    assert client.get(f"/api/people/{ada}/suggestions", headers=h).json() == ["Cy"]
    assert client.get(f"/api/people/{ada}/degree/{cy}", headers=h).json() == {"degree": 2}

    assert client.put(f"/api/people/{ada}/job", json={"company": " Initech ", "title": " Engineer "}, headers=h).status_code == 200
    assert client.put(f"/api/people/{bob}/job", json={"company": "initech", "title": "Manager"}, headers=h).status_code == 200
    view = client.get(f"/api/people/{ada}", headers=h).json()
    assert view["company"] == "Initech" and view["title"] == "Engineer"
    assert client.get(f"/api/people/{ada}/colleagues", headers=h).json() == ["bob"]
    assert client.put(f"/api/people/{ada}/job", json={"company": "Globex", "title": "Lead"}, headers=h).status_code == 200
    assert client.get(f"/api/people/{bob}/colleagues", headers=h).json() == []

    client.post(f"/api/people/{bob}/posts", json={"text": "first"}, headers=h)
    client.post(f"/api/people/{ada}/posts", json={"text": "own"}, headers=h)
    client.post(f"/api/people/{bob}/posts", json={"text": "second"}, headers=h)
    assert client.post(f"/api/people/{bob}/posts", json={"text": "  "}, headers=h).status_code == 400
    assert client.get(f"/api/people/{ada}/feed", headers=h).json() == [
        {"author": "bob", "text": "second"},
        {"author": "bob", "text": "first"},
    ]

    assert client.delete(f"/api/people/{ada}/connections/{bob}", headers=h).status_code == 204
    assert client.get(f"/api/people/{ada}", headers=h).json()["connections"] == []

    assert client.delete(f"/api/people/{bob}", headers=h).status_code == 204
    assert client.get(f"/api/people/{bob}", headers=h).status_code == 404
    assert client.delete(f"/api/people/{bob}", headers=h).status_code == 404


def test_jobs_and_fit(client, ai):
    h = auth(client, "jobs-user")
    pid = add(client, h, "Ada", "Analyst", ["math"])
    assert client.post("/api/jobs", json={"title": "x", "company": " ", "description": ""}, headers=h).status_code == 400
    jid = client.post("/api/jobs", json={"title": " zz Dev ", "company": " Acme ", "description": " d "}, headers=h).json()["id"]
    client.post("/api/jobs", json={"title": "aa Ops", "company": "Acme", "description": ""}, headers=h)
    assert [j["title"] for j in client.get("/api/jobs", headers=h).json()] == ["aa Ops", "zz Dev"]
    assert client.get(f"/api/jobs/{jid}", headers=h).json() == {"id": jid, "title": "zz Dev", "company": "Acme", "description": "d"}

    fit = client.post(f"/api/jobs/{jid}/fit", json={"person_id": pid}, headers=h).json()
    assert fit == {"score": 80, "reasons": ["Demo reason."]}
    assert ai.calls[-1][1]["person"]["skills"] == ["math"]
    calls = len(ai.calls)
    assert client.post(f"/api/jobs/{jid}/fit", json={"person_id": "999"}, headers=h).json() is None
    assert len(ai.calls) == calls
    ai.fit_answer = None
    assert client.post(f"/api/jobs/{jid}/fit", json={"person_id": pid}, headers=h).json() is None


def test_ask_and_internal_search(client):
    h = auth(client, "ask-user")
    add(client, h, "Zoe", "", ["Pelican"])
    add(client, h, "adam", "", ["pelican", "x"])
    assert client.post("/api/ai/ask", json={"question": "who?"}, headers=h).json() == {"answer": "A demo answer."}
    me = client.get("/api/auth/me", headers=h).json()["id"]
    resp = client.get("/internal/people/search", params={"skill": "PELICAN"},
                      headers={"X-Internal-Token": "internal-dev-token", "X-Owner-Id": me})
    assert resp.json() == {"names": ["adam", "Zoe"]}
    assert client.get("/internal/people/search", params={"skill": "x"}).status_code == 403


def test_users_are_isolated(client):
    a = auth(client, "iso-a")
    secret = add(client, a, "Secret")
    b = auth(client, "iso-b")
    assert client.get("/api/people", headers=b).json() == []
    assert client.get(f"/api/people/{secret}", headers=b).status_code == 404
    mine = add(client, b, "Mine")
    assert client.post(f"/api/people/{mine}/connections", json={"target_id": secret}, headers=b).status_code == 409
    assert client.post("/api/auth/login", json={"username": "iso-a", "password": "wrong"}).status_code == 401
    assert client.post("/api/auth/signup", json={"username": "iso-a", "password": "x"}).status_code == 409
