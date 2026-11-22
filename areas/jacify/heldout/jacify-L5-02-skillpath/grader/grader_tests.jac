import ai;
import tempfile;
import from jaclang.testing.testing { JacTestClient }
import from jaclang.byllm.lib { MockLLM, MockToolCall }
import from catalog {
    TopicSummary, TopicView, Resource, add_topic, list_topics, get_topic, remove_topic, set_learned,
    add_resource, tagged
}
import from paths { add_prerequisite, remove_prerequisite, prerequisites, study_order, related, ready }
import from ai { Plan, study_plan, ask, needs_first }

# The demo models as the student declared them, before any test swaps them out.
glob DEMO_PLAN: any = ai.plan_llm,
     DEMO_ASK: any = ai.ask_llm;

def call(client: JacTestClient, name: str, body: dict[str, any]) -> any {
    resp = client.post(f"/function/{name}", json=body);
    assert resp.status_code == 200;
    return resp.json()["data"]["result"];
}

def new_topic(name: str, summary: str = "", hours: int = 1, tags: list[str] = []) -> str {
    s = add_topic(name, summary, hours, tags);
    if s is None {
        raise AssertionError(f"add_topic({name!r}) returned None");
    }
    return s.id;
}

def view(topic_id: str) -> TopicView {
    v = get_topic(topic_id);
    if v is None {
        raise AssertionError("get_topic returned None for a real topic");
    }
    return v;
}

def names(topics: list[TopicSummary]) -> list[str] {
    return [t.name for t in topics];
}

def ready_names(suffix: str) -> list[str] {
    return [t.name for t in ready() if t.name.endswith(suffix)];
}

# What the model was sent, as text. str() of the request escapes quotes (user's -> user\'s), so undo that.
def sent_text(m: MockLLM, i: int) -> str {
    return str(m.seen[i]).replace("\\'", "'");
}

def tools_text(m: MockLLM) -> str {
    return str(m.sent("tools")).replace("\\'", "'");
}

def plan_model(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    ai.plan_llm = m;
    return m;
}

def ask_model(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    ai.ask_llm = m;
    return m;
}

test "the demo models hold the demo answers" {
    assert isinstance(DEMO_PLAN, MockLLM) and isinstance(DEMO_ASK, MockLLM);
    assert len(DEMO_PLAN.outputs) >= 20 and len(DEMO_ASK.outputs) >= 20;
    first = DEMO_PLAN.outputs[0];
    assert isinstance(first, Plan);
    assert first.sessions == ["Demo session."] and first.hours == 3;
    assert DEMO_ASK.outputs[0] == "A demo answer.";
}

test "add_topic trims, cleans the tags and stores the topic" {
    tid = new_topic("  Linear Algebra ", " Vectors ", 12, [" Math", "math", "", "  ", "Basics "]);
    assert [s.id for s in list_topics() if s.name == "Linear Algebra"] == [tid];
    v = view(tid);
    assert v.id == tid and v.name == "Linear Algebra" and v.summary == "Vectors" and v.hours == 12;
    assert v.tags == ["basics", "math"];
    assert v.learned is False and v.requires == [] and v.unlocks == [] and v.resources == [];
    assert get_topic("not-a-topic") is None;
}

test "add_topic rejects blank and duplicate names and negative hours" {
    before = len(list_topics());
    assert add_topic("   ", "x", 1, []) is None;
    assert add_topic("Geometry", "", 0, []) is not None;
    assert add_topic("geometry", "", 1, []) is None;
    assert add_topic(" GEOMETRY ", "", 1, []) is None;
    assert add_topic("Negative", "", -1, []) is None;
    assert len(list_topics()) == before + 1;
}

test "list_topics sorts by name ignoring case and shows what is learned" {
    b = new_topic("bravo-l");
    new_topic("Alpha-l");
    assert set_learned(b, True);
    got = [(t.name, t.learned) for t in list_topics() if t.name.endswith("-l")];
    assert got == [("Alpha-l", False), ("bravo-l", True)];
}

test "set_learned marks and unmarks a topic and refuses unknown ids" {
    t = new_topic("learn-me");
    assert set_learned(t, True);
    assert view(t).learned is True;
    assert set_learned(t, False);
    assert view(t).learned is False;
    assert not set_learned("not-a-topic", True);
}

test "add_resource keeps trimmed resources in the order added" {
    t = new_topic("res-topic");
    assert add_resource(t, " Book ", " http://b.example ");
    assert add_resource(t, "Video", "http://v.example");
    assert not add_resource(t, "  ", "http://x.example");
    assert not add_resource(t, "No url", "  ");
    assert not add_resource("not-a-topic", "t", "u");
    got = [(r.title, r.url) for r in view(t).resources];
    assert got == [("Book", "http://b.example"), ("Video", "http://v.example")];
}

test "tagged lists the topics with a tag ignoring case, sorted by name" {
    new_topic("tg-zeta", "", 1, ["Pelican-7"]);
    new_topic("tg-Alpha", "", 1, ["x", "pelican-7"]);
    new_topic("tg-other", "", 1, ["pelican"]);
    assert names(tagged(" PELICAN-7 ")) == ["tg-Alpha", "tg-zeta"];
    assert tagged("no-such-tag") == [];
}

test "add_prerequisite links once and shows requires and unlocks both ways" {
    a = new_topic("pr-a");
    b = new_topic("pr-B");
    c = new_topic("pr-c");
    assert add_prerequisite(c, a);
    assert add_prerequisite(c, b);
    v = view(c);
    assert names(v.requires) == ["pr-a", "pr-B"];
    assert v.requires[1].id == b;
    assert names(view(a).unlocks) == ["pr-c"];
    assert view(a).requires == [];
    assert not add_prerequisite(c, a);
    assert not add_prerequisite(a, a);
    assert not add_prerequisite(a, "not-a-topic");
    assert not add_prerequisite("not-a-topic", a);
    assert len(view(c).requires) == 2;
}

test "add_prerequisite refuses a link that would make a loop" {
    a = new_topic("loop-a");
    b = new_topic("loop-b");
    c = new_topic("loop-c");
    d = new_topic("loop-d");
    assert add_prerequisite(b, a);
    assert add_prerequisite(c, b);
    assert not add_prerequisite(a, b);
    assert not add_prerequisite(a, c);
    assert add_prerequisite(a, d);
    assert not add_prerequisite(d, c);
    assert names(view(a).requires) == ["loop-d"];
    assert view(d).requires == [];
}

test "remove_prerequisite removes only that link" {
    a = new_topic("rp-a");
    b = new_topic("rp-b");
    c = new_topic("rp-c");
    add_prerequisite(c, a);
    add_prerequisite(c, b);
    assert not remove_prerequisite(a, c);
    assert remove_prerequisite(c, a);
    assert names(view(c).requires) == ["rp-b"];
    assert view(a).unlocks == [];
    assert not remove_prerequisite(c, a);
    assert not remove_prerequisite(c, "not-a-topic");
    # With the link gone, the old direction is no longer a loop.
    assert add_prerequisite(a, c);
}

test "remove_topic removes the topic, its links both ways and its tag" {
    a = new_topic("rm-a");
    b = new_topic("rm-b", "", 1, ["rm-tag-31"]);
    c = new_topic("rm-c", "", 1, ["rm-tag-31"]);
    add_prerequisite(b, a);
    add_prerequisite(c, b);
    add_resource(b, "Book", "http://b.example");
    assert remove_topic(b);
    assert get_topic(b) is None;
    assert view(a).unlocks == [];
    assert view(c).requires == [];
    assert names(tagged("rm-tag-31")) == ["rm-c"];
    assert "rm-b" not in names(list_topics());
    assert study_order(c) == ["rm-c"];
    assert not remove_topic(b);
}

test "prerequisites lists what a topic needs within a number of steps" {
    a = new_topic("dp-a");
    b = new_topic("dp-B");
    c = new_topic("dp-c");
    d = new_topic("dp-d");
    e = new_topic("dp-e");
    lone = new_topic("dp-lone");
    # e needs c and d; c and d both need b; b needs a.
    add_prerequisite(e, d);
    add_prerequisite(e, c);
    add_prerequisite(c, b);
    add_prerequisite(d, b);
    add_prerequisite(b, a);
    assert prerequisites(e, 1) == ["dp-c", "dp-d"];
    assert prerequisites(e, 2) == ["dp-B", "dp-c", "dp-d"];
    assert prerequisites(e, 3) == ["dp-a", "dp-B", "dp-c", "dp-d"];
    assert prerequisites(e, 50) == ["dp-a", "dp-B", "dp-c", "dp-d"];
    assert prerequisites(e, 0) == [];
    assert prerequisites(a, 5) == [];
    assert prerequisites(lone, 3) == [];
    assert prerequisites("not-a-topic", 2) == [];
}

test "study_order puts every topic after what it needs, first by name when free" {
    alg = new_topic("so-algebra");
    trig = new_topic("so-Trig");
    calc = new_topic("so-calculus");
    stats = new_topic("so-stats");
    ml = new_topic("so-ml");
    add_prerequisite(ml, stats);
    add_prerequisite(ml, calc);
    add_prerequisite(calc, trig);
    add_prerequisite(calc, alg);
    add_prerequisite(stats, alg);
    assert study_order(ml) == ["so-algebra", "so-stats", "so-Trig", "so-calculus", "so-ml"];
    assert study_order(calc) == ["so-algebra", "so-Trig", "so-calculus"];
    assert study_order(alg) == ["so-algebra"];
}

test "study_order leaves out learned topics but keeps what they need" {
    a = new_topic("sl-a");
    b = new_topic("sl-b");
    c = new_topic("sl-c");
    lone = new_topic("sl-lone");
    add_prerequisite(c, b);
    add_prerequisite(b, a);
    assert study_order(c) == ["sl-a", "sl-b", "sl-c"];
    set_learned(b, True);
    assert study_order(c) == ["sl-a", "sl-c"];
    set_learned(c, True);
    assert study_order(c) == ["sl-a"];
    assert study_order(lone) == ["sl-lone"];
    set_learned(lone, True);
    assert study_order(lone) == [];
    assert study_order("not-a-topic") == [];
}

test "related ranks other topics by shared tags, then by name" {
    me = new_topic("rl-me", "", 1, ["rl-x", "rl-y", "rl-z"]);
    new_topic("rl-two-b", "", 1, ["rl-x", "rl-y"]);
    new_topic("rl-Two-a", "", 1, ["rl-y", "rl-z", "rl-other"]);
    new_topic("rl-three", "", 1, ["rl-z", "rl-x", "rl-y"]);
    new_topic("rl-one", "", 1, ["rl-z"]);
    new_topic("rl-none", "", 1, ["rl-other"]);
    assert related(me) == ["rl-three", "rl-Two-a", "rl-two-b", "rl-one"];
    assert related(new_topic("rl-untagged")) == [];
    assert related("not-a-topic") == [];
}

test "ready lists unlearned topics whose prerequisites are all learned" {
    a = new_topic("rd-a");
    b = new_topic("rd-b");
    c = new_topic("rd-c");
    d = new_topic("rd-D");
    add_prerequisite(b, a);
    add_prerequisite(c, a);
    add_prerequisite(c, b);
    assert ready_names("rd-a") == ["rd-a"];
    assert ready_names("rd-b") == [];
    assert "rd-D" in names(ready());
    set_learned(a, True);
    assert [n for n in names(ready()) if n.startswith("rd-")] == ["rd-b", "rd-D"];
    set_learned(b, True);
    assert [n for n in names(ready()) if n.startswith("rd-")] == ["rd-c", "rd-D"];
    assert [t.learned for t in ready() if t.name == "rd-c"] == [False];
}

test "study_plan returns the model's plan and sends the topic and what is still to learn" {
    first = new_topic("plan-first-quokka-71");
    done = new_topic("plan-done-wombat-52");
    t = new_topic("Platypus Taming", "summary-otter-88", 4173);
    add_prerequisite(t, first);
    add_prerequisite(t, done);
    set_learned(done, True);
    m = plan_model([Plan(sessions=["Read.", "Practise."], hours=9)]);
    got = study_plan(t);
    if got is None {
        raise AssertionError("study_plan returned None");
    }
    assert got.sessions == ["Read.", "Practise."] and got.hours == 9;
    sent = sent_text(m, 0);
    for want in ["Platypus Taming", "summary-otter-88", "4173", "plan-first-quokka-71"] {
        assert want in sent, want;
    }
    assert "plan-done-wombat-52" not in sent;
}

test "the plan descriptions reach the model" {
    t = new_topic("desc-topic");
    m = plan_model([Plan(sessions=[], hours=1)]);
    study_plan(t);
    sent = sent_text(m, 0);
    assert "Plan the study sessions for learning a topic" in sent;
    assert "Total hours of study the plan needs" in sent;
}

test "study_plan gives None for an unknown topic without calling the model" {
    m = plan_model([Plan(sessions=[], hours=1)]);
    assert study_plan("not-a-topic") is None;
    assert m.seen == [];
}

test "study_plan gives None for an unconvertible answer" {
    t = new_topic("bad-topic");
    plan_model(["sorry, I cannot do that"] * 10);
    assert study_plan(t) is None;
}

test "study_plan does not hide other errors" {
    t = new_topic("err-topic");
    plan_model([]);
    raised = False;
    try {
        study_plan(t);
    } except IndexError {
        raised = True;
    }
    assert raised;
}

test "needs_first lists what a topic needs directly, by name ignoring case" {
    ml = new_topic("nf-Machine Learning");
    s = new_topic("nf-stats");
    c = new_topic("nf-Calculus");
    a = new_topic("nf-algebra");
    add_prerequisite(ml, s);
    add_prerequisite(ml, c);
    add_prerequisite(c, a);
    assert needs_first("  NF-machine learning ") == ["nf-Calculus", "nf-stats"];
    assert needs_first("nf-algebra") == [];
    assert needs_first("no-such-topic") == [];
}

test "ask returns the model's answer and sends the question" {
    m = ask_model(["Forty-two."]);
    assert ask("quokka-question-55?") == "Forty-two.";
    assert "quokka-question-55" in sent_text(m, 0);
    assert "Answer a question about the user's learning plan" in sent_text(m, 0);
}

test "ask lets the model call needs_first and sends back its result" {
    t = new_topic("tool-narwhal-9");
    add_prerequisite(t, new_topic("tool-target-44"));
    m = ask_model([MockToolCall(tool=needs_first, args={"topic": "tool-narwhal-9"}), "Found it."]);
    assert ask("What comes before tool-narwhal-9?") == "Found it.";
    assert len(m.seen) == 2;
    assert "tool-target-44" in sent_text(m, 1);
    assert "must be learned right before" in tools_text(m);
}

test "endpoints refuse callers who are not logged in" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        assert client.post("/function/list_topics", json={}).status_code == 401;
        assert client.post("/function/add_topic", json={"name": "x", "summary": "", "hours": 1, "tags": []}).status_code == 401;
        assert client.post("/function/study_order", json={"topic_id": "x"}).status_code == 401;
        assert client.post("/function/ready", json={}).status_code == 401;
        assert client.post("/function/study_plan", json={"topic_id": "x"}).status_code == 401;
        assert client.post("/function/ask", json={"question": "x"}).status_code == 401;
    } finally {
        client.close();
    }
}

test "each user sees and changes only their own topics" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        client.register_user("alice", "pass-word-123");
        a = call(client, "add_topic", {"name": "Secret", "summary": "", "hours": 2, "tags": ["shared-tag"]})["id"];
        b = call(client, "add_topic", {"name": "Other", "summary": "", "hours": 1, "tags": ["shared-tag"]})["id"];
        assert call(client, "add_prerequisite", {"topic_id": a, "requires_id": b}) is True;
        client.register_user("bob", "pass-word-456");
        assert call(client, "list_topics", {}) == [];
        assert call(client, "ready", {}) == [];
        assert call(client, "get_topic", {"topic_id": a}) is None;
        assert call(client, "tagged", {"tag": "shared-tag"}) == [];
        assert call(client, "study_order", {"topic_id": a}) == [];
        assert call(client, "related", {"topic_id": a}) == [];
        assert call(client, "study_plan", {"topic_id": a}) is None;
        mine = call(client, "add_topic", {"name": "Bobs", "summary": "", "hours": 1, "tags": ["shared-tag"]})["id"];
        assert call(client, "add_prerequisite", {"topic_id": mine, "requires_id": a}) is False;
        assert call(client, "set_learned", {"topic_id": a, "learned": True}) is False;
        assert call(client, "remove_topic", {"topic_id": a}) is False;
        assert call(client, "related", {"topic_id": mine}) == [];
        client.login("alice", "pass-word-123");
        assert [t["name"] for t in call(client, "list_topics", {})] == ["Other", "Secret"];
        assert call(client, "study_order", {"topic_id": a}) == ["Other", "Secret"];
        assert [t["name"] for t in call(client, "tagged", {"tag": "shared-tag"})] == ["Other", "Secret"];
    } finally {
        client.close();
    }
}
