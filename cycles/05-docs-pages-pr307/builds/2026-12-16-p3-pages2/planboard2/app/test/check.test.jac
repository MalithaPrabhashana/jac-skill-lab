def good -> dict[str, any] {
    return {
        "project": "p",
        "start": "2027-01-04",
        "holidays": [],
        "people": ["ann", "bob"],
        "teams": [{"name": "eng", "members": ["ann"]}],
        "items": [
            {"name": "a", "kind": "task", "estimate": 2, "done": False, "lead": "ann"},
            {
                "name": "ok",
                "kind": "approval",
                "approver": "bob",
                "waits_for": [{"item": "a", "gap": 1, "reason": "settle"}],
            },
            {"name": "end", "kind": "milestone", "waits_for": [{"item": "ok"}]},
        ],
    };
}

def item_of(data: dict[str, any], called: str) -> dict[str, any] {
    items: list[dict[str, any]] = data["items"];
    return [i for i in items if i["name"] == called][0];
}

def has_problem(problems: list[str], text: str) -> bool {
    return any([text in pr for pr in problems]);
}

test "a good plan has no problems" {
    assert plan_problems(good()) == [];
}

test "loops are found and named, at any distance" {
    data = good();
    item_of(data, "a")["waits_for"] = [{"item": "end"}];
    problems = plan_problems(data);
    assert problems == ["loop: a waits for end waits for ok waits for a"], f"{problems}";
}

test "an item that waits for itself is a loop" {
    data = good();
    item_of(data, "end")["waits_for"] = [{"item": "end"}];
    assert plan_problems(data) == ["loop: end waits for end"];
}

test "approvals with no approver or with an estimate" {
    data = good();
    del item_of(data, "ok")["approver"];
    item_of(data, "ok")["estimate"] = 3;
    problems = plan_problems(data);
    assert has_problem(problems, "approval 'ok' has no approver");
    assert has_problem(problems, "approval 'ok' has an estimate");
}

test "milestones with people" {
    data = good();
    item_of(data, "end")["lead"] = "ann";
    item_of(data, "end")["helpers"] = ["bob"];
    problems = plan_problems(data);
    assert problems == [
        "milestone 'end' has people (ann, bob): nobody is assigned to a milestone",
    ], f"{problems}";
}

test "names that do not exist" {
    data = good();
    item_of(data, "a")["lead"] = "anne";
    item_of(data, "a")["helpers"] = ["cy"];
    item_of(data, "ok")["approver"] = "dee";
    item_of(data, "end")["waits_for"] = [{"item": "ghost"}];
    teams: list[dict[str, any]] = data["teams"];
    teams[0]["members"] = ["zoe"];
    problems = plan_problems(data);
    assert len(problems) == 5, f"{problems}";
    for nm in ["anne", "cy", "dee", "ghost", "zoe"] {
        assert has_problem(problems, f"\"{nm}\""), nm;
    }
}

test "every problem is reported, not only the first" {
    data = good();
    del item_of(data, "ok")["approver"];
    item_of(data, "end")["lead"] = "ann";
    item_of(data, "a")["waits_for"] = [{"item": "end"}];
    item_of(data, "a")["estimate"] = "two";
    data["start"] = "soon";
    problems = plan_problems(data);
    assert len(problems) == 5, f"{problems}";
    assert has_problem(problems, "loop:");
}

test "a misshapen file is reported, not crashed on" {
    data: dict[str, any] = {
        "project": 3,
        "items": [7, {"kind": "task"}, {"name": "m", "kind": "milestone", "done": True}],
        "people": "ann",
    };
    problems = plan_problems(data);
    assert has_problem(problems, "no project name");
    assert has_problem(problems, "start date");
    assert has_problem(problems, "people is not a list");
    assert has_problem(problems, "item 1 is not an object");
    assert has_problem(problems, "item 2 has no name");
    assert has_problem(problems, "marked done by hand");
}
