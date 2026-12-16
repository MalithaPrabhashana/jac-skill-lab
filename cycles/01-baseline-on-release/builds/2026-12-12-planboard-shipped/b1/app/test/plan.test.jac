def sample -> Plan {
    plan = Plan(project="Garage", start=date(2026, 1, 5));
    for who in ["Ann", "Bob"] {
        plan.add_person(who);
    }
    plan.add_task("Dig", 3);
    return plan;
}

def refused(work: Callable[[], None]) -> str {
    try {
        work();
    } except PlanError as e {
        return str(e);
    }
    return "";
}

test "a name is used once for each kind of thing" {
    plan = sample();
    assert "already an item" in refused(lambda { plan.add_milestone("Dig"); });
    assert "already a person" in refused(lambda { plan.add_person("Ann"); });
    plan.add_team("Ann");
}

test "a person can be in several teams, once in each" {
    plan = sample();
    ann = plan.person("Ann");
    for called in ["Build", "Design"] {
        join_team(ann, plan.add_team(called));
    }
    assert [t.name for t in ann.teams()] == ["Build", "Design"];
    assert [p.name for p in plan.team("Build").members()] == ["Ann"];
    assert "already in team" in refused(lambda { join_team(ann, plan.team("Build")); });
}

test "a task has one lead at most and any number of helpers" {
    plan = sample();
    pour = plan.add_task("Pour", 1);
    pour.assign(plan.person("Ann"), Role.LEAD);
    assert "already has a lead, 'Ann'"
        in refused(lambda { pour.assign(plan.person("Bob"), Role.LEAD); });
    assert "already on" in refused(lambda { pour.assign(plan.person("Ann"), Role.HELPER); });
    pour.assign(plan.person("Bob"), Role.HELPER);
    pour.assign(plan.add_person("Cy"), Role.HELPER);
    assert [(j.person.name, j.role.value) for j in pour.jobs()] == [
        ("Ann", "lead"),
        ("Bob", "helper"),
        ("Cy", "helper"),
    ];
}

test "an approval takes one day and has its approver" {
    plan = sample();
    approval = plan.add_approval("Inspect", plan.person("Bob"));
    assert approval.days() == 1 and approval.approver().name == "Bob";
    assert [(j.item.name, j.role) for j in plan.person("Bob").jobs()] == [
        ("Inspect", Role.APPROVER),
    ];
}

test "milestones are reached through each other and never marked by hand" {
    plan = sample();
    dig = plan.item("Dig");
    first = plan.add_milestone("First");
    last = plan.add_milestone("Last");
    last +>:Waits:+> first;
    first +>:Waits:+> dig;
    plan.settle();
    assert not first.done and not last.done;
    assert "never marked by hand" in refused(lambda { last.mark_done(); });
    dig.mark_done();
    plan.settle();
    assert first.done and last.done;
}

test "milestones in a loop are never reached" {
    plan = sample();
    a = plan.add_milestone("a");
    b = plan.add_milestone("b");
    a +>:Waits:+> b;
    b +>:Waits:+> a;
    plan.settle();
    assert not a.done and not b.done;
}
