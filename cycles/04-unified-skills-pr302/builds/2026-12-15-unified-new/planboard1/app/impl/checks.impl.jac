impl item_problems(item: Item) -> list[str] {
    found: list[str] = [];
    leads = [p.name for p in [item <-:Leads:<-]];
    helpers = [p.name for p in [item <-:Helps:<-]];
    approvers = sorted([p.name for p in [item <-:Approves:<-]]);
    if isinstance(item, Task) {
        if item.estimate is None {
            found.append(f"task '{item.name}' has no estimate");
        } elif item.estimate < 1 {
            found.append(
                f"task '{item.name}' has an estimate of {item.estimate}; a task takes 1 working "
                f"day or more",
            );
        }
        if len(leads) > 1 {
            found.append(f"task '{item.name}' has {len(leads)} leads; a task has one lead at most");
        }
        if approvers {
            found.append(
                f"task '{item.name}' has an approver ({', '.join(approvers)}); only approvals have "
                f"one",
            );
        }
    } elif isinstance(item, Approval) {
        if not approvers {
            found.append(f"approval '{item.name}' has no approver");
        } elif len(approvers) > 1 {
            found.append(
                f"approval '{item.name}' has {len(approvers)} approvers ({', '.join(approvers)}); "
                f"it has exactly one",
            );
        }
        if item.estimate is not None {
            found.append(
                f"approval '{item.name}' has an estimate ({item.estimate}); an approval always "
                f"takes 1 working day and has none",
            );
        }
        if leads or helpers {
            found.append(
                f"approval '{item.name}' has a lead or helpers "
                f"({', '.join(sorted(leads + helpers))}); it has its approver only",
            );
        }
    } elif isinstance(item, Milestone) {
        people = sorted(leads + helpers + approvers);
        if people {
            found.append(
                f"milestone '{item.name}' has people assigned ({', '.join(people)}); a milestone "
                f"has nobody",
            );
        }
        if item.estimate is not None {
            found.append(
                f"milestone '{item.name}' has an estimate ({item.estimate}); a milestone takes no "
                f"time",
            );
        }
        if item.done {
            found.append(
                f"milestone '{item.name}' is marked done by hand; a milestone is done when "
                f"everything it waits for is done",
            );
        }
    }
    return found;
}

impl plan_problems(loaded: list[str]) -> list[str] {
    found = list(loaded);
    for loop in all_loops() {
        found.append("loop: " + " -> ".join([i.name for i in loop]) + " (each waits for the next)");
    }
    for item in all_items() {
        found.extend(item_problems(item));
    }
    return found;
}

impl check_report(loaded: list[str]) -> list[str] {
    found = plan_problems(loaded);
    if not found {
        return ["no problems found"];
    }
    return found + [f"{len(found)} problem" + ("" if len(found) == 1 else "s") + " found"];
}
