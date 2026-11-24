import ai;
import tempfile;
import from jaclang.testing.testing { JacTestClient }
import from jaclang.byllm.lib { MockLLM, MockToolCall }
import from store {
    PersonSummary, PersonView, Suggestion, add_person, list_people, get_person, remove_person,
    connect, disconnect, suggestions, intro_path
}
import from ai { Brief, person_brief, ask, who_knows }

# The demo models as the student declared them, before any test swaps them out.
glob DEMO_BRIEF: any = ai.brief_llm,
     DEMO_ASK: any = ai.ask_llm;

def call(client: JacTestClient, name: str, body: dict[str, any]) -> any {
    resp = client.post(f"/function/{name}", json=body);
    assert resp.status_code == 200;
    return resp.json()["data"]["result"];
}

def new_person(name: str, about: str = "") -> PersonSummary {
    s = add_person(name, about);
    if s is None {
        raise AssertionError(f"add_person({name!r}) returned None");
    }
    return s;
}

def view(person_id: str) -> PersonView {
    v = get_person(person_id);
    if v is None {
        raise AssertionError("get_person returned None for a real person");
    }
    return v;
}

def conn_names(person_id: str) -> list[str] {
    return [s.name for s in view(person_id).connections];
}

def pairs(found: list[Suggestion]) -> list[tuple[str, int]] {
    return [(s.name, s.shared) for s in found];
}

# What the model was sent, as text. str() of the request escapes quotes (user's -> user\'s), so undo that.
def sent_text(m: MockLLM, i: int) -> str {
    return str(m.seen[i]).replace("\\'", "'");
}

def tools_text(m: MockLLM) -> str {
    return str(m.sent("tools")).replace("\\'", "'");
}

def brief_model(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    ai.brief_llm = m;
    return m;
}

def ask_model(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    ai.ask_llm = m;
    return m;
}

test "the demo models hold the demo answers" {
    assert isinstance(DEMO_BRIEF, MockLLM) and isinstance(DEMO_ASK, MockLLM);
    assert len(DEMO_BRIEF.outputs) >= 20 and len(DEMO_ASK.outputs) >= 20;
    first = DEMO_BRIEF.outputs[0];
    assert isinstance(first, Brief);
    assert first.headline == "A demo brief." and first.topics == ["demo", "people"];
    assert DEMO_ASK.outputs[0] == "A demo reply.";
}

test "add_person trims the name and the about text" {
    s = new_person("  Ada Lovelace  ", " met at the museum ");
    assert s.name == "Ada Lovelace";
    v = view(s.id);
    assert v.id == s.id and v.name == "Ada Lovelace" and v.about == "met at the museum";
    assert v.connections == [];
}

test "add_person rejects blank and duplicate names" {
    before = len(list_people());
    assert add_person("   ", "x") is None;
    assert add_person("Quentin", "") is not None;
    assert add_person("quentin", "") is None;
    assert add_person(" QUENTIN ", "") is None;
    assert len(list_people()) == before + 1;
}

test "list_people sorts by name ignoring case" {
    new_person("bravo-l");
    new_person("Alpha-l");
    new_person("charlie-l");
    got = [s.name for s in list_people() if s.name.endswith("-l")];
    assert got == ["Alpha-l", "bravo-l", "charlie-l"];
}

test "connect joins two people both ways and refuses bad connections" {
    a = new_person("con-a");
    b = new_person("con-b");
    assert connect(a.id, b.id);
    assert conn_names(a.id) == ["con-b"];
    assert conn_names(b.id) == ["con-a"];
    assert not connect(a.id, b.id);
    assert not connect(b.id, a.id);
    assert not connect(a.id, a.id);
    assert not connect(a.id, "not-a-person");
    assert not connect("not-a-person", b.id);
    assert conn_names(a.id) == ["con-b"] and conn_names(b.id) == ["con-a"];
}

test "get_person lists connections sorted by name with their ids" {
    hub = new_person("hub-p", "the middle");
    z = new_person("zulu-p");
    y = new_person("Yankee-p");
    x = new_person("xray-p");
    connect(hub.id, z.id);
    connect(y.id, hub.id);
    connect(hub.id, x.id);
    v = view(hub.id);
    assert v.name == "hub-p" and v.about == "the middle" and v.id == hub.id;
    assert [s.name for s in v.connections] == ["xray-p", "Yankee-p", "zulu-p"];
    assert v.connections[1].id == y.id;
    assert get_person("not-a-person") is None;
}

test "disconnect works from either side and removes only that connection" {
    a = new_person("dis-a");
    b = new_person("dis-b");
    c = new_person("dis-c");
    connect(a.id, b.id);
    connect(a.id, c.id);
    assert disconnect(b.id, a.id);
    assert conn_names(a.id) == ["dis-c"] and conn_names(b.id) == [];
    assert not disconnect(a.id, b.id);
    assert disconnect(a.id, c.id);
    assert conn_names(c.id) == [];
    assert not disconnect(a.id, "not-a-person");
}

test "remove_person removes the person and their connections" {
    a = new_person("rm-a");
    b = new_person("rm-b");
    c = new_person("rm-c");
    connect(a.id, b.id);
    connect(b.id, c.id);
    assert remove_person(b.id);
    assert get_person(b.id) is None;
    assert conn_names(a.id) == [] and conn_names(c.id) == [];
    assert "rm-b" not in [s.name for s in list_people()];
    assert not remove_person(b.id);
}

test "suggestions rank people by shared connections, then by name" {
    me = new_person("sg-me");
    f1 = new_person("sg-f1");
    f2 = new_person("sg-f2");
    f3 = new_person("sg-f3");
    x = new_person("sg-x");
    y = new_person("Sg-y");
    w = new_person("sg-w");
    connect(me.id, f1.id);
    connect(me.id, f2.id);
    connect(f3.id, me.id);
    connect(x.id, f1.id);
    connect(f2.id, x.id);
    connect(f3.id, x.id);
    connect(f1.id, y.id);
    connect(w.id, f2.id);
    connect(w.id, f3.id);
    assert pairs(suggestions(me.id)) == [("sg-x", 3), ("sg-w", 2), ("Sg-y", 1)];
}

test "suggestions leave out the person, direct connections and people two steps out" {
    me = new_person("sx-me");
    a = new_person("sx-a");
    b = new_person("sx-b");
    far = new_person("sx-far");
    beyond = new_person("sx-beyond");
    connect(me.id, a.id);
    connect(me.id, b.id);
    connect(a.id, b.id);
    connect(b.id, far.id);
    connect(far.id, beyond.id);
    assert pairs(suggestions(me.id)) == [("sx-far", 1)];
    loner = new_person("sx-loner");
    assert suggestions(loner.id) == [];
    assert suggestions("not-a-person") == [];
}

test "intro_path finds the shortest chain, both ends included" {
    a = new_person("ip-a");
    b = new_person("ip-b");
    c = new_person("ip-c");
    d = new_person("ip-d");
    e = new_person("ip-e");
    f = new_person("ip-f");
    connect(a.id, b.id);
    connect(b.id, c.id);
    connect(c.id, d.id);
    connect(d.id, e.id);
    connect(a.id, f.id);
    connect(f.id, d.id);
    assert intro_path(a.id, e.id) == ["ip-a", "ip-f", "ip-d", "ip-e"];
    assert intro_path(a.id, c.id) == ["ip-a", "ip-b", "ip-c"];
    assert intro_path(a.id, b.id) == ["ip-a", "ip-b"];
}

test "intro_path follows connections against the order they were made" {
    a = new_person("rev-a");
    b = new_person("rev-b");
    c = new_person("rev-c");
    connect(b.id, a.id);
    connect(c.id, b.id);
    assert intro_path(a.id, c.id) == ["rev-a", "rev-b", "rev-c"];
    assert intro_path(c.id, a.id) == ["rev-c", "rev-b", "rev-a"];
}

test "intro_path handles cycles, no chain, the same person and unknown ids" {
    a = new_person("cy-a");
    b = new_person("cy-b");
    c = new_person("cy-c");
    lone = new_person("cy-lone");
    connect(a.id, b.id);
    connect(b.id, c.id);
    connect(c.id, a.id);
    assert intro_path(a.id, c.id) == ["cy-a", "cy-c"];
    assert intro_path(a.id, lone.id) == [];
    assert intro_path(a.id, a.id) == ["cy-a"];
    assert intro_path(a.id, "not-a-person") == [];
    assert intro_path("not-a-person", a.id) == [];
}

test "person_brief returns the model's brief and sends the person and their connections" {
    p = new_person("Grace-b", "quokka-about-7731");
    q = new_person("pelican-friend-12");
    connect(p.id, q.id);
    m = brief_model([Brief(headline="Short.", topics=["compilers"])]);
    got = person_brief(p.id);
    if got is None {
        raise AssertionError("person_brief returned None");
    }
    assert got.headline == "Short." and got.topics == ["compilers"];
    sent = sent_text(m, 0);
    assert "Grace-b" in sent and "quokka-about-7731" in sent and "pelican-friend-12" in sent;
}

test "the brief descriptions reach the model" {
    p = new_person("desc-b", "x");
    m = brief_model([Brief(headline="h", topics=[])]);
    person_brief(p.id);
    sent = sent_text(m, 0);
    assert "Write a short brief about one contact" in sent;
    assert "Up to three lowercase topics to talk about" in sent;
}

test "person_brief gives None for an unknown person without calling the model" {
    m = brief_model([Brief(headline="h", topics=[])]);
    assert person_brief("not-a-person") is None;
    assert m.seen == [];
}

test "person_brief gives None for an unconvertible answer" {
    p = new_person("bad-answer-b", "x");
    brief_model(["sorry, I cannot do that"] * 10);
    assert person_brief(p.id) is None;
}

test "person_brief does not hide other errors" {
    p = new_person("other-error-b", "x");
    brief_model([]);
    raised = False;
    try {
        person_brief(p.id);
    } except IndexError {
        raised = True;
    }
    assert raised;
}

test "ask returns the model's answer and sends the question" {
    m = ask_model(["Forty-two."]);
    assert ask("quokka-question-55?") == "Forty-two.";
    assert "quokka-question-55" in sent_text(m, 0);
    assert "Answer a question about the user's contacts" in sent_text(m, 0);
}

test "who_knows matches the name ignoring case and lists connections sorted" {
    p = new_person("Wk-Target");
    connect(p.id, new_person("wk-zed").id);
    connect(new_person("Wk-amy").id, p.id);
    assert who_knows("  wk-target ") == ["Wk-amy", "wk-zed"];
    assert who_knows("no-such-person-anywhere") == [];
}

test "ask lets the model call who_knows and sends back its result" {
    p = new_person("tool-target");
    connect(p.id, new_person("narwhal-friend-9").id);
    m = ask_model([MockToolCall(tool=who_knows, args={"name": "tool-target"}), "Found them."]);
    assert ask("Who does tool-target know?") == "Found them.";
    assert len(m.seen) == 2;
    assert "narwhal-friend-9" in sent_text(m, 1);
    assert "connected to the contact with this name" in tools_text(m);
}

test "endpoints refuse callers who are not logged in" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        assert client.post("/function/list_people", json={}).status_code == 401;
        assert client.post("/function/add_person", json={"name": "x", "about": ""}).status_code == 401;
        assert client.post("/function/intro_path", json={"from_id": "a", "to_id": "b"}).status_code == 401;
        assert client.post("/function/person_brief", json={"person_id": "a"}).status_code == 401;
        assert client.post("/function/ask", json={"question": "x"}).status_code == 401;
    } finally {
        client.close();
    }
}

test "each user sees and changes only their own people" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        client.register_user("alice", "pass-word-123");
        a = call(client, "add_person", {"name": "Secret", "about": "alice only"})["id"];
        b = call(client, "add_person", {"name": "Other", "about": ""})["id"];
        c = call(client, "add_person", {"name": "Third", "about": ""})["id"];
        assert call(client, "connect", {"a_id": a, "b_id": b}) is True;
        assert call(client, "connect", {"a_id": b, "b_id": c}) is True;
        client.register_user("bob", "pass-word-456");
        assert call(client, "list_people", {}) == [];
        assert call(client, "get_person", {"person_id": a}) is None;
        assert call(client, "suggestions", {"person_id": a}) == [];
        assert call(client, "intro_path", {"from_id": a, "to_id": c}) == [];
        assert call(client, "person_brief", {"person_id": a}) is None;
        mine = call(client, "add_person", {"name": "Bobs", "about": ""})["id"];
        assert call(client, "connect", {"a_id": mine, "b_id": a}) is False;
        assert call(client, "disconnect", {"a_id": a, "b_id": b}) is False;
        assert call(client, "remove_person", {"person_id": a}) is False;
        client.login("alice", "pass-word-123");
        assert [s["name"] for s in call(client, "list_people", {})] == ["Other", "Secret", "Third"];
        assert call(client, "intro_path", {"from_id": a, "to_id": c}) == ["Secret", "Other", "Third"];
        got = call(client, "suggestions", {"person_id": a});
        assert [(s["name"], s["shared"]) for s in got] == [("Third", 1)];
    } finally {
        client.close();
    }
}
