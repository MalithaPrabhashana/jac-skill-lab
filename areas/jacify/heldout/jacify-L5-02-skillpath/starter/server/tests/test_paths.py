from tests.conftest import add, auth, need


def names(client, h, path):
    return client.get(path, headers=h).json()


def test_prerequisites_refuse_loops_and_repeats(client):
    h = auth(client, "loops")
    a, b, c = add(client, h, "A"), add(client, h, "B"), add(client, h, "C")
    assert need(client, h, b, a) == 200
    assert need(client, h, c, b) == 200
    assert need(client, h, b, a) == 409
    assert need(client, h, a, a) == 409
    assert need(client, h, a, c) == 409
    view = client.get(f"/api/topics/{b}", headers=h).json()
    assert [t["name"] for t in view["requires"]] == ["A"] and [t["name"] for t in view["unlocks"]] == ["C"]
    assert client.delete(f"/api/topics/{c}/prerequisites/{b}", headers=h).status_code == 204
    assert client.delete(f"/api/topics/{c}/prerequisites/{b}", headers=h).status_code == 404
    assert need(client, h, a, c) == 200


def test_depth_order_related_and_ready(client):
    h = auth(client, "paths")
    alg = add(client, h, "Algebra", tags=["math"])
    calc = add(client, h, "Calculus", tags=["math", "analysis"])
    stats = add(client, h, "statistics", tags=["math", "data", "analysis"])
    ml = add(client, h, "Machine Learning", tags=["data", "analysis"])
    need(client, h, calc, alg)
    need(client, h, stats, alg)
    need(client, h, ml, calc)
    need(client, h, ml, stats)

    assert names(client, h, f"/api/topics/{ml}/prerequisites?depth=1") == ["Calculus", "statistics"]
    assert names(client, h, f"/api/topics/{ml}/prerequisites?depth=2") == ["Algebra", "Calculus", "statistics"]
    assert names(client, h, f"/api/topics/{ml}/prerequisites?depth=0") == []
    assert names(client, h, f"/api/topics/{ml}/study-order") == ["Algebra", "Calculus", "statistics", "Machine Learning"]
    assert names(client, h, f"/api/topics/{ml}/related") == ["statistics", "Calculus"]
    assert names(client, h, f"/api/topics/{calc}/related") == ["statistics", "Algebra", "Machine Learning"]
    assert [t["name"] for t in names(client, h, "/api/ready")] == ["Algebra"]

    client.put(f"/api/topics/{alg}/learned", json={"learned": True}, headers=h)
    assert names(client, h, f"/api/topics/{ml}/study-order") == ["Calculus", "statistics", "Machine Learning"]
    assert [t["name"] for t in names(client, h, "/api/ready")] == ["Calculus", "statistics"]
