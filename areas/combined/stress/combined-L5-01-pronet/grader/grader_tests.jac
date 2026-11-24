import ai;
import tempfile;
import from jaclang.testing.testing { JacTestClient }
import from jaclang.byllm.lib { MockLLM, MockToolCall }
import from store {
    Person, Knows, Company, WorksAt, PersonSummary, PersonView, add_person, list_people, get_person,
    remove_person, connect, disconnect, set_job, colleagues, suggestions, degree
}
import from feed { Post, Wrote, PostView, add_post, feed }
import from openings { Job, JobSummary, JobView, add_job, list_jobs, get_job }
import from ai { Fit, job_fit, ask, search_people }

# The demo models as the student declared them, before any test swaps them out.
glob DEMO_FIT: any = ai.fit_llm,
     DEMO_ASK: any = ai.ask_llm;

def call(client: JacTestClient, name: str, body: dict[str, any]) -> any {
    resp = client.post(f"/function/{name}", json=body);
    assert resp.status_code == 200;
    return resp.json()["data"]["result"];
}

def new_person(name: str, headline: str = "", skills: list[str] = []) -> str {
    s = add_person(name, headline, skills);
    if s is None {
        raise AssertionError(f"add_person({name!r}) returned None");
    }
    return s.id;
}

def view(person_id: str) -> PersonView {
    v = get_person(person_id);
    if v is None {
        raise AssertionError("get_person returned None for a real person");
    }
    return v;
}

def node_of(name: str) -> Person {
    return [p for p in [root -->][?:Person] if p.name == name][0];
}

def names(people: list[PersonSummary]) -> list[str] {
    return [p.name for p in people];
}

def new_job(title: str, company: str = "Acme", description: str = "") -> str {
    j = add_job(title, company, description);
    if j is None {
        raise AssertionError(f"add_job({title!r}) returned None");
    }
    return j.id;
}

# What the model was sent, as text. str() of the request escapes quotes (user's -> user\'s), so undo that.
def sent_text(m: MockLLM, i: int) -> str {
    return str(m.seen[i]).replace("\\'", "'");
}

def tools_text(m: MockLLM) -> str {
    return str(m.sent("tools")).replace("\\'", "'");
}

def fit_model(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    ai.fit_llm = m;
    return m;
}

def ask_model(outs: list[any]) -> MockLLM {
    m = MockLLM(outputs=outs);
    ai.ask_llm = m;
    return m;
}

test "the demo models hold the demo answers" {
    assert isinstance(DEMO_FIT, MockLLM) and isinstance(DEMO_ASK, MockLLM);
    assert len(DEMO_FIT.outputs) >= 20 and len(DEMO_ASK.outputs) >= 20;
    first = DEMO_FIT.outputs[0];
    assert isinstance(first, Fit);
    assert first.score == 80 and first.reasons == ["Demo reason."];
    assert DEMO_ASK.outputs[0] == "A demo answer.";
}

test "add_person trims, cleans the skills and attaches a person to root" {
    pid = new_person("  Ada Lovelace ", " Analyst ", [" Math", "math", "", "  ", "Poetry "]);
    p = node_of("Ada Lovelace");
    assert pid == jid(p);
    assert p.headline == "Analyst" and p.skills == ["math", "poetry"];
}

test "add_person rejects blank and duplicate names" {
    before = len([root -->][?:Person]);
    assert add_person("   ", "x", []) is None;
    assert add_person("Grace", "", []) is not None;
    assert add_person("grace", "", []) is None;
    assert add_person(" GRACE ", "", []) is None;
    assert len([root -->][?:Person]) == before + 1;
}

test "list_people sorts by name ignoring case" {
    new_person("bob-l");
    new_person("Alice-l");
    assert [n for n in names(list_people()) if n.endswith("-l")] == ["Alice-l", "bob-l"];
}

test "connect adds one Knows edge and refuses bad or repeated connections" {
    a = new_person("c-a");
    b = new_person("c-b");
    assert connect(a, b);
    assert [p.name for p in [node_of("c-a") ->:Knows:->]] == ["c-b"];
    assert not connect(a, b);
    assert not connect(b, a);
    assert not connect(a, a);
    assert not connect(a, "not-a-person");
    assert not connect("not-a-person", b);
    assert len([node_of("c-a") ->:Knows:->]) + len([node_of("c-b") ->:Knows:->]) == 1;
}

test "get_person shows the connections both ways, sorted by name" {
    hub = new_person("hub", "Builder", ["jac"]);
    z = new_person("zed-v");
    y = new_person("Yan-v");
    x = new_person("xi-v");
    connect(hub, z);
    connect(y, hub);
    connect(hub, x);
    v = view(hub);
    assert v.id == hub and v.name == "hub" and v.headline == "Builder" and v.skills == ["jac"];
    assert names(v.connections) == ["xi-v", "Yan-v", "zed-v"];
    assert v.connections[1].id == y;
    assert names(view(y).connections) == ["hub"];
    assert v.company == "" and v.title == "";
    assert get_person("not-a-person") is None;
}

test "disconnect removes the connection whichever way it points" {
    a = new_person("d-a");
    b = new_person("d-b");
    c = new_person("d-c");
    connect(a, b);
    connect(c, a);
    assert disconnect(b, a);
    assert disconnect(a, c);
    assert view(a).connections == [];
    assert not disconnect(a, b);
}

test "set_job links one company, reuses it ignoring case and replaces the old job" {
    a = new_person("j-a");
    b = new_person("j-b");
    assert set_job(a, " Initech ", " Engineer ");
    assert set_job(b, "initech", "Manager");
    assert len([c for c in [root -->][?:Company] if c.name.lower() == "initech"]) == 1;
    v = view(a);
    assert v.company == "Initech" and v.title == "Engineer";
    assert colleagues(a) == ["j-b"];
    assert set_job(a, "Globex", "Lead");
    v = view(a);
    assert v.company == "Globex" and v.title == "Lead";
    assert len([node_of("j-a") ->:WorksAt:->]) == 1;
    assert colleagues(b) == [];
    assert not set_job(a, "   ", "x");
    assert not set_job("not-a-person", "Acme", "x");
    assert view(a).company == "Globex";
}

test "colleagues lists the others at the same company, sorted" {
    a = new_person("col-a");
    b = new_person("Col-b");
    c = new_person("col-c");
    set_job(a, "Umbrella", "x");
    set_job(c, "Umbrella", "y");
    set_job(b, "UMBRELLA", "z");
    assert colleagues(a) == ["Col-b", "col-c"];
    assert colleagues(new_person("col-none")) == [];
    assert colleagues("not-a-person") == [];
}

test "remove_person removes the person, their connections, job and posts" {
    a = new_person("rm-a");
    b = new_person("rm-b");
    connect(a, b);
    set_job(b, "Hooli", "x");
    add_post(b, "rm-post-77");
    assert remove_person(b);
    assert get_person(b) is None;
    assert view(a).connections == [];
    assert feed(a) == [];
    texts: list[str] = [];
    for q in [root -->][?:Person] {
        texts.extend([x.text for x in [q ->:Wrote:->][?:Post]]);
    }
    assert "rm-post-77" not in texts;
    assert len([c for c in [root -->][?:Company] if c.name == "Hooli"]) == 1;
    assert not remove_person(b);
}

test "suggestions are people two connections away, most mutual first" {
    me = new_person("s-me");
    f1 = new_person("s-f1");
    f2 = new_person("s-f2");
    f3 = new_person("s-f3");
    zed = new_person("s-Zed");
    amy = new_person("s-amy");
    bo = new_person("s-bo");
    far = new_person("s-far");
    connect(me, f1);
    connect(f2, me);
    connect(me, f3);
    connect(f1, zed);
    connect(zed, f2);
    connect(f3, zed);
    connect(f1, amy);
    connect(bo, f2);
    connect(f1, f2);
    connect(zed, far);
    assert suggestions(me) == ["s-Zed", "s-amy", "s-bo"];
    assert suggestions("not-a-person") == [];
}

test "degree counts the fewest connections either way" {
    a = new_person("dg-a");
    b = new_person("dg-b");
    c = new_person("dg-c");
    d = new_person("dg-d");
    lone = new_person("dg-lone");
    connect(a, b);
    connect(c, b);
    connect(c, d);
    connect(d, a);
    assert degree(a, a) == 0;
    assert degree(a, b) == 1;
    assert degree(b, a) == 1;
    assert degree(a, c) == 2;
    assert degree(b, d) == 2;
    assert degree(a, lone) == -1;
    assert degree(a, "not-a-person") == -1;
}

test "add_post attaches a Wrote edge and refuses empty or unknown" {
    a = new_person("p-a");
    assert add_post(a, "  hello world  ");
    posts = [node_of("p-a") ->:Wrote:->][?:Post];
    assert len(posts) == 1 and posts[0].text == "hello world";
    assert not add_post(a, "   ");
    assert not add_post("not-a-person", "x");
}

test "feed shows the connections' posts newest first, not the person's own" {
    me = new_person("f-me");
    a = new_person("f-a");
    b = new_person("f-b");
    stranger = new_person("f-stranger");
    connect(me, a);
    connect(b, me);
    add_post(a, "first");
    add_post(me, "my own");
    add_post(b, "second");
    add_post(stranger, "not mine");
    add_post(a, "third");
    got = [(p.author, p.text) for p in feed(me)];
    assert got == [("f-a", "third"), ("f-b", "second"), ("f-a", "first")];
    assert [p.text for p in feed(a)] == ["my own"];
    assert feed("not-a-person") == [];
}

test "jobs are added, trimmed, listed by title and read back" {
    assert add_job("  ", "Acme", "x") is None;
    assert add_job("Role", "  ", "x") is None;
    z = new_job(" zz-Tester ", " Acme ", " finds bugs ");
    a = new_job("aa-Dev");
    assert [j.title for j in list_jobs() if j.title.startswith("zz-") or j.title.startswith("aa-")] == ["aa-Dev", "zz-Tester"];
    v = get_job(z);
    if v is None {
        raise AssertionError("get_job returned None for a real job");
    }
    assert v.id == z and v.title == "zz-Tester" and v.company == "Acme" and v.description == "finds bugs";
    assert get_job("not-a-job") is None;
}

test "job_fit returns the model's fit and sends the job and the person" {
    j = new_job("Platypus Wrangler", "Zoo-Co-55", "desc-quokka-88");
    p = new_person("fit-person", "Keeper of wombats", ["otter-skill-31"]);
    m = fit_model([Fit(score=42, reasons=["Close."])]);
    got = job_fit(j, p);
    if got is None {
        raise AssertionError("job_fit returned None");
    }
    assert got.score == 42 and got.reasons == ["Close."];
    sent = sent_text(m, 0);
    for want in ["Platypus Wrangler", "Zoo-Co-55", "desc-quokka-88", "fit-person", "Keeper of wombats", "otter-skill-31"] {
        assert want in sent, want;
    }
}

test "the fit descriptions reach the model" {
    j = new_job("desc-job");
    p = new_person("desc-person");
    m = fit_model([Fit(score=1, reasons=[])]);
    job_fit(j, p);
    sent = sent_text(m, 0);
    assert "Rate how well a person fits a job" in sent;
    assert "From 0 to 100, how well the person fits the job" in sent;
}

test "job_fit gives None for an unknown job or person without calling the model" {
    j = new_job("unk-job");
    p = new_person("unk-person");
    m = fit_model([Fit(score=1, reasons=[])]);
    assert job_fit("not-a-job", p) is None;
    assert job_fit(j, "not-a-person") is None;
    assert m.seen == [];
}

test "job_fit gives None for an unconvertible answer" {
    j = new_job("bad-job");
    p = new_person("bad-person");
    fit_model(["sorry, I cannot do that"] * 10);
    assert job_fit(j, p) is None;
}

test "job_fit does not hide other errors" {
    j = new_job("err-job");
    p = new_person("err-person");
    fit_model([]);
    raised = False;
    try {
        job_fit(j, p);
    } except IndexError {
        raised = True;
    }
    assert raised;
}

test "search_people matches a skill ignoring case, sorted by name" {
    new_person("sp-Zoe", "", ["Pelican-9"]);
    new_person("sp-adam", "", ["x", "pelican-9"]);
    new_person("sp-none", "", ["pelican"]);
    assert search_people("PELICAN-9") == ["sp-adam", "sp-Zoe"];
    assert search_people("no-such-skill") == [];
}

test "ask returns the model's answer and sends the question" {
    m = ask_model(["Forty-two."]);
    assert ask("quokka-question-55?") == "Forty-two.";
    assert "quokka-question-55" in sent_text(m, 0);
    assert "Answer a question about the user's network" in sent_text(m, 0);
}

test "ask lets the model call search_people and sends back its result" {
    new_person("tool-target", "", ["narwhal-9"]);
    m = ask_model([MockToolCall(tool=search_people, args={"skill": "narwhal-9"}), "Found them."]);
    assert ask("Who knows narwhal-9?") == "Found them.";
    assert len(m.seen) == 2;
    assert "tool-target" in sent_text(m, 1);
    assert "who have a skill" in tools_text(m);
}

test "endpoints refuse callers who are not logged in" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        assert client.post("/function/list_people", json={}).status_code == 401;
        assert client.post("/function/add_person", json={"name": "x", "headline": "", "skills": []}).status_code == 401;
        assert client.post("/function/feed", json={"person_id": "x"}).status_code == 401;
        assert client.post("/function/list_jobs", json={}).status_code == 401;
        assert client.post("/function/ask", json={"question": "x"}).status_code == 401;
    } finally {
        client.close();
    }
}

test "each user sees and changes only their own network" {
    client = JacTestClient.from_file("main.jac", base_path=tempfile.mkdtemp());
    try {
        client.register_user("alice", "pass-word-123");
        a = call(client, "add_person", {"name": "Secret", "headline": "", "skills": ["x"]})["id"];
        b = call(client, "add_person", {"name": "Other", "headline": "", "skills": []})["id"];
        assert call(client, "connect", {"a_id": a, "b_id": b}) is True;
        assert call(client, "add_post", {"person_id": b, "text": "alice post"}) is True;
        j = call(client, "add_job", {"title": "Alice job", "company": "A", "description": ""})["id"];
        client.register_user("bob", "pass-word-456");
        assert call(client, "list_people", {}) == [];
        assert call(client, "list_jobs", {}) == [];
        assert call(client, "get_person", {"person_id": a}) is None;
        assert call(client, "feed", {"person_id": a}) == [];
        assert call(client, "suggestions", {"person_id": a}) == [];
        assert call(client, "job_fit", {"job_id": j, "person_id": a}) is None;
        mine = call(client, "add_person", {"name": "Bobs", "headline": "", "skills": []})["id"];
        assert call(client, "connect", {"a_id": mine, "b_id": a}) is False;
        assert call(client, "remove_person", {"person_id": a}) is False;
        client.login("alice", "pass-word-123");
        assert [s["name"] for s in call(client, "list_people", {})] == ["Other", "Secret"];
        assert [p["text"] for p in call(client, "feed", {"person_id": a})] == ["alice post"];
    } finally {
        client.close();
    }
}
