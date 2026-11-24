import tempfile;
import from jaclang.testing.testing { JacTestClient }

test "topics need a login" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    assert client.post("/function/list_topics", json={}).status_code == 401;
    client.register_user("alice", "pass-word-123");

    resp = client.post("/function/add_topic", json={"name": "Algebra", "summary": "Basics", "hours": 5, "tags": ["math", "Math", " "]});
    topic = resp.json()["data"]["result"];
    assert topic["name"] == "Algebra";
    assert topic["learned"] == False;

    dup = client.post("/function/add_topic", json={"name": "algebra ", "summary": "", "hours": 1, "tags": []});
    assert dup.json()["data"]["result"] is None;

    neg = client.post("/function/add_topic", json={"name": "Neg", "summary": "", "hours": -1, "tags": []});
    assert neg.json()["data"]["result"] is None;

    listed = client.post("/function/list_topics", json={}).json()["data"]["result"];
    assert len(listed) == 1;

    view = client.post("/function/get_topic", json={"topic_id": topic["id"]}).json()["data"]["result"];
    assert view["tags"] == ["math"];
    assert view["resources"] == [];

    added_res = client.post("/function/add_resource", json={"topic_id": topic["id"], "title": "Book", "url": "http://x"}).json()["data"]["result"];
    assert added_res == True;
    bad_res = client.post("/function/add_resource", json={"topic_id": topic["id"], "title": "", "url": "http://x"}).json()["data"]["result"];
    assert bad_res == False;

    view2 = client.post("/function/get_topic", json={"topic_id": topic["id"]}).json()["data"]["result"];
    assert len(view2["resources"]) == 1;
    assert view2["resources"][0]["title"] == "Book";
    assert view2["resources"][0]["url"] == "http://x";

    second = client.post("/function/add_topic", json={"name": "Calculus", "summary": "", "hours": 10, "tags": ["math"]}).json()["data"]["result"];

    ok = client.post("/function/add_prerequisite", json={"topic_id": second["id"], "requires_id": topic["id"]}).json()["data"]["result"];
    assert ok == True;
    loop = client.post("/function/add_prerequisite", json={"topic_id": topic["id"], "requires_id": second["id"]}).json()["data"]["result"];
    assert loop == False;

    order = client.post("/function/study_order", json={"topic_id": second["id"]}).json()["data"]["result"];
    assert order == ["Algebra", "Calculus"];

    near = client.post("/function/prerequisites", json={"topic_id": second["id"], "depth": 2}).json()["data"]["result"];
    assert near == ["Algebra"];

    rel = client.post("/function/related", json={"topic_id": second["id"]}).json()["data"]["result"];
    assert rel == ["Algebra"];

    ready0 = client.post("/function/ready", json={}).json()["data"]["result"];
    assert len(ready0) == 1 and ready0[0]["name"] == "Algebra";

    learn_ok = client.post("/function/set_learned", json={"topic_id": topic["id"], "learned": True}).json()["data"]["result"];
    assert learn_ok == True;
    ready1 = client.post("/function/ready", json={}).json()["data"]["result"];
    names = [t["name"] for t in ready1];
    assert "Calculus" in names;

    rm = client.post("/function/remove_prerequisite", json={"topic_id": second["id"], "requires_id": topic["id"]}).json()["data"]["result"];
    assert rm == True;
    rm_again = client.post("/function/remove_prerequisite", json={"topic_id": second["id"], "requires_id": topic["id"]}).json()["data"]["result"];
    assert rm_again == False;

    plan = client.post("/function/study_plan", json={"topic_id": second["id"]}).json()["data"]["result"];
    assert plan["sessions"] == ["Demo session."];
    assert plan["hours"] == 3;

    missing_plan = client.post("/function/study_plan", json={"topic_id": "nope"}).json()["data"]["result"];
    assert missing_plan is None;

    answer = client.post("/function/ask", json={"question": "What should I study?"}).json()["data"]["result"];
    assert answer == "A demo answer.";

    tagged = client.post("/function/tagged", json={"tag": "MATH"}).json()["data"]["result"];
    assert len(tagged) == 2;

    del_ok = client.post("/function/remove_topic", json={"topic_id": topic["id"]}).json()["data"]["result"];
    assert del_ok == True;
    del_again = client.post("/function/remove_topic", json={"topic_id": topic["id"]}).json()["data"]["result"];
    assert del_again == False;

    # A second user never sees alice's data.
    client.register_user("bob", "pass-word-456");
    bob_list = client.post("/function/list_topics", json={}).json()["data"]["result"];
    assert bob_list == [];

    client.close();
}
