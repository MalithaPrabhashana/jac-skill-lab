impl table(rows: list[list[str]]) -> list[str] {
    widths: list[int] = [];
    for row in rows {
        for (at, cell) in enumerate(row) {
            if at == len(widths) {
                widths.append(0);
            }
            widths[at] = max(widths[at], len(cell));
        }
    }
    return [
        "  ".join([cell.ljust(widths[at]) for (at, cell) in enumerate(row)]).rstrip()
        for row in rows
    ];
}

impl days_text(n: int) -> str {
    return f"{n} working day" if n == 1 else f"{n} working days";
}

impl state(item: Item) -> str {
    return "done" if item.done else "open";
}

impl names(people: list[Person]) -> str {
    return ", ".join([p.name for p in people]);
}

impl who(item: Item) -> str {
    return ", ".join([f"{on.role()} {[on <--][0].name}" for on in [edge item <-:OnItem:<-]]);
}

impl items_lines(plan: Plan) -> list[str] {
    return table([[state(i)] + item_row(i) for i in plan.items()]) or ["The plan has no items."];
}

impl people_lines(plan: Plan) -> list[str] {
    rows: list[list[str]] = [];
    for p in plan.people() {
        teams = ", ".join([t.name for t in [p <-:Member:<-]]);
        rows.append([p.name, f"in {teams}" if teams else "in no team"]);
    }
    return table(rows) or ["The plan has no people."];
}

impl teams_lines(plan: Plan) -> list[str] {
    return table([[t.name, names([t ->:Member:->]) or "nobody yet"] for t in plan.teams()]) or [
        "The plan has no teams.",
    ];
}

impl item_lines(item: Item) -> list[str] {
    lines = [f"{item.name}", f"  kind: {item.kind()}", f"  state: {state(item)}"];
    lines.append(f"  {'estimate' if isinstance(item, Task) else 'takes'}: {length(item)}");
    for on in [edge item <-:OnItem:<-] {
        lines.append(f"  {on.role()}: {[on <--][0].name}");
    }
    if isinstance(item, Task) and not [item <-:Leads:<-] {
        lines.append("  lead: nobody yet");
    }
    earlier = [wait_row(w, [w -->][0]) for w in [edge item ->:Waits:->]];
    later = [wait_row(w, [w <--][0]) for w in [edge item <-:Waits:<-]];
    lines.append("  waits for:" if earlier else "  waits for: nothing");
    lines += [f"    {line}" for line in table(earlier)];
    lines.append("  waited for by:" if later else "  waited for by: nothing");
    lines += [f"    {line}" for line in table(later)];
    return lines;
}

impl length(item: Item) -> str {
    return days_text(item.days()) if item.days() else "no time";
}

impl wait_row(link: Waits, other: Item) -> list[str] {
    gap = f"gap {days_text(link.gap)}" if link.gap else "no gap";
    return [state(other), other.name, gap, link.reason];
}

impl person_lines(person: Person) -> list[str] {
    teams = ", ".join([t.name for t in [person <-:Member:<-]]);
    rows = [
        [on.role(), [on -->][0].name]
        for on in [edge person ->:OnItem:->]
        if not [on -->][0].done
    ];
    lines = [
        person.name,
        f"  teams: {teams or 'none'}",
        "  open items:" if rows else "  open items: none",
    ];
    return lines + [f"    {line}" for line in table(rows)];
}

impl team_lines(team: Team) -> list[str] {
    members = [team ->:Member:->];
    lines = [team.name, "  members:" if members else "  members: none"];
    rows = [[p.name, f"leads {open_text(len([p ->:Leads:->][?done == False]))}"] for p in members];
    return lines + [f"    {line}" for line in table(rows)];
}

impl open_text(n: int) -> str {
    return f"{n} open item" if n == 1 else f"{n} open items";
}

impl item_row(item: Item) -> list[str] {
    return [item.name, item.kind(), length(item), who(item)];
}

impl steps_text(n: int) -> str {
    return f"{n} step away" if n == 1 else f"{n} steps away";
}

impl reached_lines(reached: list[Reached]) -> list[str] {
    return table([[steps_text(r.steps)] + item_row(r.item) for r in reached]);
}

impl schedule_lines(planned: Schedule) -> list[str] {
    rows = [["item", "kind", "starts", "finishes", "room to slip"]];
    for slot in planned.slots {
        rows.append([
            slot.item.name,
            slot.item.kind(),
            slot.first(planned.calendar).isoformat(),
            slot.last(planned.calendar).isoformat(),
            days_text(slot.slack) if slot.slack else "none: on the longest chain",
        ]);
    }
    return table(rows);
}
