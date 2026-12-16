import from datetime { date }

def chain(names: str) -> Plan {
    plan = Plan(project="p", start=date(2026, 1, 5));
    for name in names {
        plan.add_task(name, 1);
    }
    return plan;
}

def link(plan: Plan, waits: list[str]) {
    for pair in waits {
        plan.item(pair[0]) +>:Waits:+> plan.item(pair[1]);
    }
}

def refusal(plan: Plan, item: str, other: str) -> str {
    try {
        add_wait(plan.item(item), plan.item(other));
    } except PlanError as e {
        return str(e);
    }
    return "";
}

test "a wait keeps its gap and reason" {
    plan = chain("AB");
    add_wait(plan.item("B"), plan.item("A"), 2, "needs 2 days to cure");
    made = [edge plan.item("B") ->:Waits:->][0];
    assert made.gap == 2 and made.reason == "needs 2 days to cure";
    assert "already waits" in refusal(plan, "B", "A");
}

test "a wait that makes a loop is refused and the loop is named" {
    plan = chain("ABCD");
    link(plan, ["BA", "CB", "DC"]);
    assert refusal(plan, "A", "A").endswith("A waits for A");
    assert refusal(plan, "A", "B").endswith("A waits for B waits for A");
    assert refusal(plan, "A", "D").endswith("A waits for D waits for C waits for B waits for A");
    assert not [plan.item("A") ->:Waits:->];
    assert refusal(plan, "D", "A") == "";
}

test "a plan with many paths has no loop" {
    plan = chain("ABCDE");
    link(plan, ["BA", "CA", "DB", "DC", "EA", "ED"]);
    assert loops_in(plan) == [];
}

test "every loop is found, and only loops" {
    plan = chain("ABCDEFG");
    link(plan, ["AB", "BA", "BC", "CB", "DC", "AE", "FF"]);
    assert [loop.tell() for loop in loops_in(plan)] == [
        "A waits for B waits for A",
        "B waits for C waits for B",
        "F waits for F",
    ];
}
