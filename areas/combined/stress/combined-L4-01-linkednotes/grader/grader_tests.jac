import ai;
import tempfile;
import from jaclang.testing.testing { JacTestClient }
import from jaclang.byllm.lib { MockLLM, MockToolCall }
import from store {
    Note, LinksTo, NoteSummary, NoteView, add_note, list_notes, get_note, delete_note, link, unlink, related
}
import from ai { Insight, note_insight, ask, find_notes }

# The demo models as the student declared them, before any test swaps them out.
glob DEMO_INSIGHT: any = ai.insight_llm,
     DEMO_ASK: any = ai.ask_llm;

def call(client: JacTestClient, name: str, body: dict[str, any]) -> any {
    resp = client.post(f"/function/{name}", json=body);
    assert resp.status_code == 200;
    return resp.json()["data"]["result"];
}

def new_note(title: str, body: str = "") -> NoteSummary {
    s = add_note(title, body);
    if s is None {
        raise AssertionError(f"add_note({title!r}) returned None");
    }
    return s;
}

def view(note_id: str) -> NoteView {
    v = get_note(note_id);
    if v is None {
        raise AssertionError("get_note returned None for a real note");
    }
    return v;
}

def node_of(title: str) -> Note {
    return [n for n in [root -->][?:Note] if n.title == title][0];
}

# What the model was sent, as text. str() of the request escapes quotes (user's -> user\'s), so undo that.
def sent_text(m: MockLLM, i: int) -> str {
    return str(m.seen[i]).replace("\\'", "'");
}

def tools_text(m: MockLLM) -> str {
    return str(m.sent("tools")).replace("\\'", "'");
}

def insight_model(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    ai.insight_llm = m;
    return m;
}

def ask_model(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    ai.ask_llm = m;
    return m;
}

test "the demo models hold the demo answers" {
    assert isinstance(DEMO_INSIGHT, MockLLM) and isinstance(DEMO_ASK, MockLLM);
    assert len(DEMO_INSIGHT.outputs) >= 20 and len(DEMO_ASK.outputs) >= 20;
    first = DEMO_INSIGHT.outputs[0];
    assert isinstance(first, Insight);
    assert first.summary == "A demo summary." and first.tags == ["demo", "notes"];
    assert DEMO_ASK.outputs[0] == "A demo answer.";
}

test "add_note trims the title and attaches a note to root" {
    s = new_note("  Graphs  ", " nodes and edges ");
    assert s.title == "Graphs";
    n = node_of("Graphs");
    assert s.id == jid(n) and n.body == "nodes and edges";
}

test "add_note rejects blank and duplicate titles" {
    before = len([root -->][?:Note]);
    assert add_note("   ", "x") is None;
    assert add_note("Kanji", "") is not None;
    assert add_note("kanji", "") is None;
    assert add_note(" KANJI ", "") is None;
    assert len([root -->][?:Note]) == before + 1;
}

test "list_notes sorts by title ignoring case" {
    new_note("beta-l");
    new_note("Alpha-l");
    got = [s.title for s in list_notes() if s.title.endswith("-l")];
    assert got == ["Alpha-l", "beta-l"];
}

test "link adds one LinksTo edge and refuses bad links" {
    a = new_note("link-a");
    b = new_note("link-b");
    assert link(a.id, b.id);
    assert [n.title for n in [node_of("link-a") ->:LinksTo:->]] == ["link-b"];
    assert not link(a.id, b.id);
    assert not link(a.id, a.id);
    assert not link(a.id, "not-a-note");
    assert not link("not-a-note", b.id);
    assert len([node_of("link-a") ->:LinksTo:->]) == 1;
}

test "get_note shows the body, links and backlinks sorted by title" {
    hub = new_note("hub", "the middle");
    z = new_note("zeta-n");
    y = new_note("Yak-n");
    x = new_note("x-n");
    link(hub.id, z.id);
    link(hub.id, y.id);
    link(x.id, hub.id);
    v = view(hub.id);
    assert v.title == "hub" and v.body == "the middle" and v.id == hub.id;
    assert [s.title for s in v.links_out] == ["Yak-n", "zeta-n"];
    assert [s.title for s in v.backlinks] == ["x-n"];
    assert v.links_out[0].id == y.id;
    assert get_note("not-a-note") is None;
}

test "unlink removes only that link" {
    a = new_note("un-a");
    b = new_note("un-b");
    c = new_note("un-c");
    link(a.id, b.id);
    link(a.id, c.id);
    assert unlink(a.id, b.id);
    assert [s.title for s in view(a.id).links_out] == ["un-c"];
    assert not unlink(a.id, b.id);
    assert not unlink(b.id, a.id);
}

test "delete_note removes the note and its links" {
    a = new_note("del-a");
    b = new_note("del-b");
    link(a.id, b.id);
    link(b.id, a.id);
    assert delete_note(b.id);
    assert get_note(b.id) is None;
    assert view(a.id).links_out == [] and view(a.id).backlinks == [];
    assert not delete_note(b.id);
}

test "related follows links up to the given depth" {
    a = new_note("r-a");
    b = new_note("r-b");
    c = new_note("r-c");
    d = new_note("r-d");
    link(a.id, b.id);
    link(b.id, c.id);
    link(c.id, d.id);
    assert related(a.id, 1) == ["r-b"];
    assert related(a.id, 2) == ["r-b", "r-c"];
    assert related(a.id, 3) == ["r-b", "r-c", "r-d"];
    assert related(a.id, 0) == [];
    assert related("not-a-note", 2) == [];
}

test "related handles cycles, leaves out the note itself and ignores backlinks" {
    a = new_note("cy-a");
    b = new_note("cy-b");
    c = new_note("cy-c");
    up = new_note("cy-up");
    link(a.id, b.id);
    link(b.id, c.id);
    link(c.id, a.id);
    link(up.id, a.id);
    assert related(a.id, 10) == ["cy-b", "cy-c"];
}

test "related counts the shortest path" {
    a = new_note("sp-a");
    b = new_note("sp-b");
    c = new_note("sp-c");
    d = new_note("sp-d");
    link(a.id, b.id);
    link(b.id, c.id);
    link(c.id, d.id);
    link(a.id, c.id);
    assert related(a.id, 2) == ["sp-b", "sp-c", "sp-d"];
}

test "note_insight returns the model's insight and sends the note" {
    n = new_note("Walkers", "quokka-body-7731");
    m = insight_model([Insight(summary="Short.", tags=["graph"])]);
    got = note_insight(n.id);
    if got is None {
        raise AssertionError("note_insight returned None");
    }
    assert got.summary == "Short." and got.tags == ["graph"];
    sent = sent_text(m, 0);
    assert "quokka-body-7731" in sent and "Walkers" in sent;
}

test "the insight descriptions reach the model" {
    n = new_note("desc-n", "b");
    m = insight_model([Insight(summary="s", tags=[])]);
    note_insight(n.id);
    sent = sent_text(m, 0);
    assert "Summarize one note and suggest tags" in sent;
    assert "Up to three lowercase tags" in sent;
}

test "note_insight gives None for an unknown note without calling the model" {
    m = insight_model([Insight(summary="s", tags=[])]);
    assert note_insight("not-a-note") is None;
    assert m.seen == [];
}

test "note_insight gives None for an unconvertible answer" {
    n = new_note("bad-answer", "b");
    insight_model(["sorry, I cannot do that"] * 10);
    assert note_insight(n.id) is None;
}

test "note_insight does not hide other errors" {
    n = new_note("other-error", "b");
    insight_model([]);
    raised = False;
    try {
        note_insight(n.id);
    } except IndexError {
        raised = True;
    }
    assert raised;
}

test "ask returns the model's answer and sends the question" {
    m = ask_model(["Forty-two."]);
    assert ask("quokka-question-55?") == "Forty-two.";
    assert "quokka-question-55" in sent_text(m, 0);
    assert "Answer a question about the user's notes" in sent_text(m, 0);
}

test "find_notes matches title or body ignoring case, sorted" {
    new_note("fn-Zebra", "plain");
    new_note("fn-apple", "has PELICAN inside");
    new_note("fn-pelican", "x");
    assert find_notes("pelican") == ["fn-apple", "fn-pelican"];
    assert find_notes("no-such-word-anywhere") == [];
}

test "ask lets the model call find_notes and sends back its result" {
    new_note("tool-target", "mentions narwhal-9");
    m = ask_model([MockToolCall(tool=find_notes, args={"word": "narwhal-9"}), "Found it."]);
    assert ask("Which note mentions narwhal-9?") == "Found it.";
    assert len(m.seen) == 2;
    assert "tool-target" in sent_text(m, 1);
    assert "contains a word" in tools_text(m);
}

test "endpoints refuse callers who are not logged in" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        assert client.post("/function/list_notes", json={}).status_code == 401;
        assert client.post("/function/add_note", json={"title": "x", "body": ""}).status_code == 401;
        assert client.post("/function/ask", json={"question": "x"}).status_code == 401;
    } finally {
        client.close();
    }
}

test "each user sees and changes only their own notes" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        client.register_user("alice", "pass-word-123");
        a = call(client, "add_note", {"title": "Secret", "body": "alice only"})["id"];
        b = call(client, "add_note", {"title": "Other", "body": ""})["id"];
        assert call(client, "link", {"from_id": a, "to_id": b}) is True;
        client.register_user("bob", "pass-word-456");
        assert call(client, "list_notes", {}) == [];
        assert call(client, "get_note", {"note_id": a}) is None;
        assert call(client, "related", {"note_id": a, "depth": 2}) == [];
        assert call(client, "note_insight", {"note_id": a}) is None;
        mine = call(client, "add_note", {"title": "Bobs", "body": ""})["id"];
        assert call(client, "link", {"from_id": mine, "to_id": a}) is False;
        assert call(client, "delete_note", {"note_id": a}) is False;
        client.login("alice", "pass-word-123");
        assert [s["title"] for s in call(client, "list_notes", {})] == ["Other", "Secret"];
        assert call(client, "related", {"note_id": a, "depth": 1}) == ["Other"];
    } finally {
        client.close();
    }
}
