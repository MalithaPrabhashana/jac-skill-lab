def doc_of(text: str) -> any {
    return json.loads(text);
}

def good -> any {
    return doc_of(
        '{"project": "P", "start": "2027-01-04", "holidays": ["2027-01-08"], "people": ["ann", '
        '"bo"], '
            + '"teams": [{"name": "eng", "members": ["ann"]}], "items": ['
            + '{"name": "a", "kind": "task", "estimate": 2, "lead": "ann", "helpers": ["bo"], '
                '"done": true}, '
            + '{"name": "ok", "kind": "approval", "approver": "bo", "waits_for": [{"item": "a", '
                '"gap": 2, "reason": "cure"}]}, '
            + '{"name": "m", "kind": "milestone", "waits_for": [{"item": "ok"}]}]}',
    );
}

test "a good plan has no problems and comes back the same" {
    doc = good();
    assert problems(doc) == [];
    build(doc);
    again = to_doc();
    assert again["people"] == ["ann", "bo"];
    assert again["teams"] == [{"name": "eng", "members": ["ann"]}];
    assert again["items"][0] == {
        "name": "a",
        "kind": "task",
        "estimate": 2,
        "lead": "ann",
        "helpers": ["bo"],
        "done": True,
    };
    assert again["items"][1]["waits_for"] == [{"item": "a", "gap": 2, "reason": "cure"}];
    assert again["items"][2] == {"name": "m", "kind": "milestone", "waits_for": [{"item": "ok"}]};
}

test "an approval with no approver or with an estimate is reported" {
    doc = doc_of(
        '{"project": "P", "start": "2027-01-04", "people": [], "items": ['
            + '{"name": "x", "kind": "approval", "estimate": 2}]}',
    );
    found = problems(doc);
    assert "approval 'x': has no approver: an approval has exactly one" in found;
    assert "approval 'x': has an estimate: an approval always takes 1 working day" in found;
}

test "a milestone with people is reported" {
    doc = doc_of(
        '{"project": "P", "start": "2027-01-04", "people": ["ann"], "items": ['
            + '{"name": "m", "kind": "milestone", "lead": "ann", "approver": "ann"}]}',
    );
    found = problems(doc);
    assert len(found) == 1;
    assert "milestone 'm': has people (lead ann, approver ann)" in found[0];
}

test "names that do not exist are reported" {
    doc = doc_of(
        '{"project": "P", "start": "2027-01-04", "people": ["ann"], '
            + '"teams": [{"name": "t", "members": ["zed"]}], "items": ['
            + '{"name": "a", "kind": "task", "estimate": 1, "lead": "ghost", "helpers": ["nemo"], '
            + '"waits_for": [{"item": "nowhere"}]}, '
            + '{"name": "b", "kind": "approval", "approver": "nobody"}]}',
    );
    found = problems(doc);
    assert found == [
        "team 't': member 'zed' is no person",
        "task 'a': lead 'ghost' is no person",
        "task 'a': helper 'nemo' is no person",
        "task 'a': waits for 'nowhere', which is no item",
        "approval 'b': approver 'nobody' is no person",
    ];
}

test "a file that is no plan is reported, not crashed on" {
    assert problems(doc_of("[1, 2]")) == ["the plan is not a JSON object"];
    found = problems(doc_of('{"items": [7, {"name": "a", "kind": "task", "estimate": "x"}]}'));
    assert "project: the plan has no project name" in found;
    assert "items: entry 1 is not an object" in found;
    assert "task 'a': estimate is a whole number of working days, 1 or more" in found;
}

test "a plan with problems is refused by load" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "store-refused.json");
    with open(path, "w") as f {
        f.write(
            '{"project": "P", "start": "2027-01-04", "items": [{"name": "m", "kind": "milestone", '
            '"estimate": 1}]}',
        );
    }
    try {
        load(path);
        assert False, "loaded a plan with a problem";
    } except PlanError as e {
        assert "a milestone takes no time" in str(e), str(e);
    }
}

test "loops are not structural problems: the graph is built with them" {
    doc = doc_of(
        '{"project": "P", "start": "2027-01-04", "items": ['
            + '{"name": "a", "kind": "task", "estimate": 1, "waits_for": [{"item": "b"}]}, '
            + '{"name": "b", "kind": "task", "estimate": 1, "waits_for": [{"item": "a"}]}]}',
    );
    assert problems(doc) == [];
    build(doc);
    assert len(waits_for(item("a"))) == 1;
}
