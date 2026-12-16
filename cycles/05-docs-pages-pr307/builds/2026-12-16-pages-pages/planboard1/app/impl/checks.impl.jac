impl loop_problems -> list[str] {
    return [f"loop: {loop_text(x)} (each waits for the next)" for x in loops()];
}

impl item_problems(it: Item) -> list[str] {
    found: list[str] = [];
    on: list[str] = [];
    for role in [LEAD, HELPER, APPROVER] {
        for p in people_in(role, it) {
            on.append(f"{p.name} ({role})");
        }
    }
    if isinstance(it, Approval) {
        approvers = people_in(APPROVER, it);
        if not approvers {
            found.append(f"approval '{it.name}' has no approver");
        } elif len(approvers) > 1 {
            found.append(
                f"approval '{it.name}' has {len(approvers)} approvers; it has exactly one"
            );
        }
        if it.estimate is not None {
            found.append(
                f"approval '{it.name}' has an estimate; an approval always takes 1 working day"
            );
        }
        others = people_in(LEAD, it) + people_in(HELPER, it);
        if others {
            found.append(
                f"approval '{it.name}' has a lead or helpers "
                f"({', '.join([p.name for p in others])}); an approval has only its approver",
            );
        }
    } elif isinstance(it, Milestone) {
        if on {
            found.append(
                f"milestone '{it.name}' has people on it: {', '.join(on)}; a milestone has nobody"
            );
        }
        if it.estimate is not None {
            found.append(f"milestone '{it.name}' has an estimate; a milestone takes no time");
        }
    } else {
        if it.estimate is None {
            found.append(f"task '{it.name}' has no estimate");
        }
        if people_in(APPROVER, it) {
            found.append(f"task '{it.name}' has an approver; a task has a lead and helpers");
        }
        if len(people_in(LEAD, it)) > 1 {
            found.append(f"task '{it.name}' has more than one lead");
        }
    }
    return found;
}

impl rule_problems -> list[str] {
    found = loop_problems();
    for it in all_items() {
        found.extend(item_problems(it));
    }
    return found;
}
