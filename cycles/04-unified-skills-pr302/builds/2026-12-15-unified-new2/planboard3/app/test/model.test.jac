glob GOOD: str = """
{"project": "p", "start": "2027-01-04", "holidays": ["2027-01-12"],
 "people": ["ann", "bob", "cy"],
 "teams": [{"name": "eng", "members": ["ann", "bob"]}, {"name": "ops", "members": ["ann"]}],
 "items": [
  {"name": "a", "kind": "task", "estimate": 2, "lead": "ann", "helpers": ["bob"], "done": true},
  {"name": "ok", "kind": "approval", "approver": "cy", "done": false, "waits": [{"for": "a", "gap": 2, "reason": "needs 2 days to cure"}]},
  {"name": "m", "kind": "milestone", "waits": [{"for": "ok"}]}
 ]}
""";

test "a plan reads into the graph and writes back the same" {
    raw = json.loads(GOOD);
    loaded = load_data(raw);
    assert loaded.problems == [];
    assert to_data() == raw;
}

test "people, teams and roles are joined in the graph" {
    load_data(json.loads(GOOD));
    a = find_item("a");
    lead = lead_of(a);
    assert lead is not None and lead.name == "ann";
    assert [h.name for h in helpers_of(a)] == ["bob"];
    approver = approver_of(find_item("ok"));
    assert approver is not None and approver.name == "cy";
    assert [t.name for t in [find_person("ann") ->:MemberOf:->]] == ["eng", "ops"];
    link = waits_for(find_item("ok"))[0];
    assert wait_target(link).name == "a"
        and link.gap == 2
        and link.reason == "needs 2 days to cure";
    assert wait_source(waited_by(find_item("a"))[0]).name == "ok";
}

test "kinds take their own time" {
    load_data(json.loads(GOOD));
    assert duration_of(find_item("a")) == 2;
    assert duration_of(find_item("ok")) == 1;
    assert duration_of(find_item("m")) == 0;
}

test "a milestone is done when everything it waits for is" {
    load_data(json.loads(GOOD));
    m = find_item("m");
    assert not is_done(m);
    find_item("ok").done = True;
    assert is_done(m);
}

test "an unknown name is a plan error" {
    load_data(json.loads(GOOD));
    try {
        find_item("nope");
        assert False, "no error";
    } except PlanError as e {
        assert "nope" in str(e);
    }
}

test "a hand-edited plan's problems are each reported" {
    loaded = load_data(json.loads("""
{"project": "p", "start": "someday", "people": ["ann"],
 "teams": [{"name": "eng", "members": ["zed"]}],
 "items": [
  {"name": "s", "kind": "approval", "estimate": 3},
  {"name": "s2", "kind": "approval", "approver": "carl"},
  {"name": "m", "kind": "milestone", "lead": "ann"},
  {"name": "t", "kind": "task", "estimate": 1, "lead": "ghost", "waits": [{"for": "nope"}]},
  {"name": "t", "kind": "task", "estimate": 1}
 ]}
"""));
    text = "\n".join(loaded.problems);
    for expected in [
        "start \"someday\" is not a date",
        "team 'eng' has member \"zed\", who is not a person",
        "approval 's' has an estimate",
        "approval 's' has no approver",
        "approval 's2' has approver 'carl', who is not a person",
        "milestone 'm' has people on it",
        "task 't' has lead 'ghost', who is not a person",
        "item 't' waits for 'nope', which is not an item",
        "item 't' appears more than once",
    ] {
        assert expected in text, expected;
    }
    assert len(loaded.problems) == 9;
}

test "a plan that is not an object is one problem" {
    assert load_data(json.loads("[1, 2]")).problems == ["the plan is not a JSON object"];
}
