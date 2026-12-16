impl sketch(lines: list[str], start: str = "2026-01-05", holidays: list[str] = []) -> Plan {
    plan = new_plan("Sketch", date.fromisoformat(start));
    plan.holidays = [date.fromisoformat(day) for day in holidays];
    add_person(plan, "Ann");
    waits: list[tuple[Item, str]] = [];
    for line in lines {
        (head, _, tail) = line.partition("<");
        words = head.split();
        item = sketch_item(plan, words[0], words[1]);
        if "lead" in words {
            assign(item, plan.person("Ann"), "lead");
        }
        for word in tail.split() {
            waits.append((item, word));
        }
    }
    for (item, word) in waits {
        (needed, _, gap) = word.partition("+");
        item +>:Waits(gap=int(gap or "0")):+> plan.item(needed);
    }
    settle(plan);
    return plan;
}

impl sketch_item(plan: Plan, name: str, size: str) -> Item {
    if size == "approval" {
        return add_approval(plan, name, plan.person("Ann"));
    }
    if size == "milestone" {
        return add_milestone(plan, name);
    }
    return add_task(plan, name, int(size));
}

impl finish_items(plan: Plan, *called: str) {
    for name in called {
        plan.item(name).done = True;
    }
    settle(plan);
}

impl steps(found: list[Step]) -> list[tuple[str, int]] {
    return [(step.item.name, step.away) for step in found];
}

impl names(items: list[Item]) -> list[str] {
    return [item.name for item in items];
}
