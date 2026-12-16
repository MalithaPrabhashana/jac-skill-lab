import from datetime { date }

def names(hops: list[Hop]) -> list[str] {
    return [h.item.name for h in hops];
}

def steps(hops: list[Hop]) -> dict[str, int] {
    return {h.item.name: h.steps for h in hops};
}

def diamond -> Plan {
    p = Plan(project="t", start=date(2027, 1, 4));
    ann = p.add_person("ann");
    spec = p.add_task("spec", 2);
    design = p.add_task("design", 3);
    api = p.add_task("api", 4);
    ui = p.add_task("ui", 2);
    joined = p.add_task("join", 1);
    ok = p.add_approval("ok", ann);
    ship = p.add_milestone("ship");
    p.assign(spec, ann, "lead");
    p.add_wait(design, spec, 0, "");
    p.add_wait(api, design, 0, "");
    p.add_wait(ui, design, 0, "");
    p.add_wait(joined, api, 0, "");
    p.add_wait(joined, ui, 0, "");
    p.add_wait(ok, joined, 0, "");
    p.add_wait(ship, ok, 0, "");
    p.add_wait(ship, spec, 0, "");
    return p;
}

test "blocked-by follows waits however far back, nearest first" {
    p = diamond();
    hops = blocked_by(p.item("ship"));
    assert names(hops) == ["ok", "spec", "join", "api", "ui", "design"], str(names(hops));
    assert steps(hops) == {"ok": 1, "spec": 1, "join": 2, "api": 3, "ui": 3, "design": 4};
}

test "blocked-by lists an item reached by many paths once, at its nearest" {
    p = diamond();
    hops = blocked_by(p.item("join"));
    assert names(hops) == ["api", "ui", "design", "spec"], str(names(hops));
    assert steps(hops)["design"] == 2;
    assert len(names(hops)) == len(set(names(hops)));
}

test "blocked-by of an item that waits for nothing is empty" {
    assert blocked_by(diamond().item("spec")) == [];
}

test "impact follows what waits, however far forward" {
    p = diamond();
    hops = impact(p.item("design"));
    assert names(hops) == ["api", "ui", "join", "ok", "ship"], str(names(hops));
    assert steps(hops) == {"api": 1, "ui": 1, "join": 2, "ok": 3, "ship": 4};
    assert impact(p.item("ship")) == [];
}

test "impact lists a shared successor once" {
    p = diamond();
    hops = impact(p.item("spec"));
    assert names(hops).count("ship") == 1;
    assert steps(hops)["ship"] == 1;
    assert len(hops) == 6;
}

test "ready lists open work whose waits are all done" {
    p = diamond();
    assert [i.name for i in ready(p)] == ["spec"];
    p.mark_done(p.item("spec"));
    assert [i.name for i in ready(p)] == ["design"];
    p.mark_done(p.item("design"));
    assert [i.name for i in ready(p)] == ["api", "ui"];
}

test "ready never lists a milestone, which is done once its waits are" {
    p = Plan(project="t", start=date(2027, 1, 4));
    a = p.add_task("a", 1);
    m = p.add_milestone("m");
    p.add_wait(m, a, 0, "");
    assert not is_done(m);
    p.mark_done(a);
    assert is_done(m);
    assert ready(p) == [];
}

test "unowned finds the nearest open item with no lead and stops" {
    p = diamond();
    hop = unowned(p.item("ship"));
    assert hop is not None;
    assert hop.item.name == "join" and hop.steps == 2;
}

test "unowned passes over led, done and milestone items" {
    p = diamond();
    ann = p.person("ann");
    p.assign(p.item("join"), ann, "lead");
    p.assign(p.item("api"), ann, "lead");
    p.mark_done(p.item("ui"));
    hop = unowned(p.item("ship"));
    assert hop is not None and hop.item.name == "design";
    p.assign(p.item("design"), ann, "lead");
    assert unowned(p.item("ship")) is None;
}

test "an approval with no approver counts as unowned" {
    p = Plan(project="t", start=date(2027, 1, 4));
    a = p.add_approval("sign", None);
    b = p.add_task("b", 1);
    p.add_wait(b, a, 0, "");
    hop = unowned(b);
    assert hop is not None and hop.item is a;
}

test "a wait that closes a loop is found and named" {
    p = diamond();
    cycle = loop_if_waits(p.item("spec"), p.item("join"));
    assert [i.name for i in cycle] == ["spec", "join", "api", "design", "spec"];
    assert loop_text(cycle)
        == "'spec' waits for 'join', which waits for 'api', which waits for 'design', which waits "
            "for 'spec'";
    assert loop_if_waits(p.item("ship"), p.item("spec")) == [];
    assert [i.name for i in loop_if_waits(p.item("ui"), p.item("ui"))] == ["ui", "ui"];
}

test "no loops in a plan without one" {
    assert loops(diamond()) == [];
    assert tangles(diamond()) == [];
}

def looped -> Plan {
    p = Plan(project="t", start=date(2027, 1, 4));
    a = p.add_task("a", 1);
    b = p.add_task("b", 1);
    c = p.add_task("c", 1);
    x = p.add_task("x", 1);
    y = p.add_task("y", 1);
    m = p.add_milestone("m");
    p.add_wait(a, b, 0, "");
    p.add_wait(b, c, 0, "");
    p.add_wait(c, a, 0, "");
    p.add_wait(b, a, 0, "");
    p.add_wait(x, y, 0, "");
    p.add_wait(y, x, 0, "");
    p.add_wait(m, a, 0, "");
    return p;
}

test "every loop in a plan is found, each named by a shortest cycle" {
    p = looped();
    found = [[i.name for i in c] for c in loops(p)];
    assert found == [["a", "b", "a"], ["x", "y", "x"]], str(found);
    groups = [[i.name for i in g] for g in tangles(p)];
    assert groups == [["a", "b", "c"], ["x", "y"]], str(groups);
}

test "walks end on a plan with loops, listing each item once" {
    p = looped();
    assert names(blocked_by(p.item("a"))) == ["b", "c"];
    assert names(blocked_by(p.item("m"))) == ["a", "b", "c"];
    assert names(impact(p.item("a"))) == ["b", "c", "m"];
    assert unowned(p.item("m")) is not None;
    assert not is_done(p.item("m"));
    assert [i.name for i in ready(p)] == [];
}
