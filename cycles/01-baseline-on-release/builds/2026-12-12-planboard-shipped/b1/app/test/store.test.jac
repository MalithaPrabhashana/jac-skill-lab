def problems(text: str) -> list[str] {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    with open(path, "w") as f {
        f.write(text);
    }
    return problems_in(path);
}

def with_items(items: str) -> list[str] {
    return problems(
        '{"project": "p", "start": "2026-01-05", "people": [{"name": "Ann"}], "items": ['
            + items
            + "]}",
    );
}

def mentions(found: list[str], text: str) -> bool {
    return any([text in problem for problem in found]);
}

test "a saved plan reads back the same" {
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    plan = Plan(project="Café", start=date(2026, 1, 5), holidays={date(2026, 1, 6)});
    ann = plan.add_person("Ann");
    join_team(ann, plan.add_team("Build"));
    dig = plan.add_task("Dig", 3, ann);
    dig.mark_done();
    dig.assign(plan.add_person("Bob"), Role.HELPER);
    ok = plan.add_approval("ok", ann);
    ok +>:Waits(gap=2, reason="cure"):+> dig;
    save_plan(plan, path);
    with open(path) as f {
        first = f.read();
    }
    again = load_plan(path);
    save_plan(again, path);
    with open(path) as f {
        assert f.read() == first;
    }
    assert again.project == "Café" and again.item("Dig").done and again.holidays == plan.holidays;
    assert [(w.gap, w.reason) for w in [edge again.item("ok") ->:Waits:->]] == [(2, "cure")];
    assert problems_in(path) == [];
}

test "check reports every problem at once" {
    found = with_items(
        '{"name": "a", "kind": "approval", "estimate": 2},'
        '{"name": "m", "kind": "milestone", "lead": "Ann"},'
        '{"name": "t", "kind": "task", "lead": "Zed", "estimate": 1, "waits_for": [{"item": "u"}, '
        '{"item": "ghost"}]},'
        '{"name": "u", "kind": "task", "estimate": 1, "waits_for": [{"item": "t"}]}',
    );
    assert mentions(found, "approval 'a' has no approver")
        and mentions(found, "approval 'a' has 'estimate'");
    assert mentions(found, "milestone 'm' has 'lead'") and mentions(found, "nobody on it");
    assert mentions(found, "lead 'Zed', who does not exist")
        and mentions(found, "'ghost', which does not exist");
    assert mentions(found, "loop: t waits for u waits for t");
    assert len(found) == 6, str(found);
}

test "check survives values of the wrong shape" {
    for text in [
        "",
        "[]",
        "{}",
        "3",
        '{"items": 4}',
        '{"project": [], "start": 5, "people": [1], "teams": {}}',
    ] {
        assert problems(text), text;
    }
    for item in [
        "7",
        "{}",
        '{"name": "x"}',
        '{"name": "x", "kind": []}',
        '{"name": "x", "kind": "task", "estimate": true}',
        '{"name": "x", "kind": "task", "estimate": 1.5}',
        '{"name": "x", "kind": "task", "estimate": 1, "waits_for": ["x"]}',
        '{"name": "x", "kind": "task", "estimate": 1, "done": "yes"}',
        '{"name": "x", "kind": "approval", "approver": ["Ann", "Bob"]}',
        '{"name": "x", "kind": "task", "estimate": 99999999999999999999}',
    ] {
        assert with_items(item), item;
    }
}

test "a plan with problems is not loaded, one with a loop is" {
    assert with_items('{"name": "t", "kind": "task"}') == ["task 't' has no estimate"];
    path = os.path.join(os.environ["NEOJAC_TEST_DIR"], "plan.json");
    try {
        load_plan(path);
        assert False, "no error";
    } except PlanError as e {
        assert "has no estimate" in str(e);
    }
    assert with_items(
        '{"name": "t", "kind": "task", "estimate": 1, "waits_for": [{"item": "t"}]}'
    ) == ["loop: t waits for t"];
    assert len(load_plan(path).items()) == 1;
}
