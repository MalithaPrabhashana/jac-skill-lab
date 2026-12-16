impl status(item: Item) -> str {
    if item.done {
        return "done";
    }
    return "open, waiting" if item.holdups() else "open, ready";
}

impl size(item: Item) -> str {
    return "no time" if item.days() == 0 else days(item.days());
}

impl days(n: int) -> str {
    return count(n, "working day");
}

impl listed(names: list[str]) -> str {
    return ", ".join(names) or "none";
}

impl item_line(item: Item) -> str {
    return f"{item.name}  ({item.kind()}, {size(item)}, {status(item)})";
}

impl items_report(plan: Plan) -> list[str] {
    return [item_line(i) for i in plan.items()] or ["The plan has no items."];
}

impl people_report(plan: Plan) -> list[str] {
    return [f"{p.name}  (teams: {listed([t.name for t in p.teams()])})" for p in plan.people()] or [
        "The plan has no people.",
    ];
}

impl teams_report(plan: Plan) -> list[str] {
    return [
        f"{t.name}  (members: {listed([p.name for p in t.members()])})"
        for t in plan.teams()
    ] or ["The plan has no teams."];
}

impl item_report(item: Item) -> list[str] {
    lines = [
        item.name,
        f"  kind: {item.kind()}",
        f"  takes: {size(item)}",
        f"  status: {status(item)}",
    ];
    jobs = item.jobs();
    if not isinstance(item, Milestone) {
        lines.append("  people:" if jobs else "  people: none");
        lines += [f"    {j.person.name}  ({j.role.value})" for j in jobs];
    }
    waits = [edge item ->:Waits:->];
    lines.append("  waits for:" if waits else "  waits for: nothing");
    lines += [wait_line([w -->][0], w) for w in waits];
    waited = [edge item <-:Waits:<-];
    lines.append("  waited for by:" if waited else "  waited for by: nothing");
    lines += [wait_line([w <--][0], w) for w in waited];
    return lines;
}

impl wait_line(other: Item, wait_edge: Waits) -> str {
    notes = [f"{other.kind()}, {status(other)}"];
    if wait_edge.gap > 0 {
        notes.append(f"gap {days(wait_edge.gap)}");
    }
    if wait_edge.reason {
        notes.append(f"reason: {wait_edge.reason}");
    }
    return f"    {other.name}  ({'; '.join(notes)})";
}

impl person_report(person: Person) -> list[str] {
    jobs = [j for j in person.jobs() if not j.item.done];
    lines = [person.name, f"  teams: {listed([t.name for t in person.teams()])}"];
    lines.append("  open items:" if jobs else "  open items: none");
    return lines + [f"    {j.item.name}  ({j.item.kind()}, {j.role.value})" for j in jobs];
}

impl open_leads(person: Person) -> int {
    return len([j for j in person.jobs() if j.role == Role.LEAD and not j.item.done]);
}

impl team_report(team: Team) -> list[str] {
    members = team.members();
    lines = [team.name, "  members:" if members else "  members: none"];
    return lines + [f"    {p.name}  (leads {count(open_leads(p), 'open item')})" for p in members];
}

impl count(n: int, what: str) -> str {
    return f"{n} {what}" + ("" if n == 1 else "s");
}

impl link_line(link: Link) -> str {
    return f"{link.item.name}  ({count(link.steps, 'step')} away; {link.item.kind()}, "
        f"{status(link.item)})";
}

impl links_report(item: Item, links: list[Link], none: str) -> list[str] {
    if item.done {
        return [f"'{item.name}' is done."];
    }
    return [link_line(link) for link in links] or [none];
}

impl blockers_report(item: Item) -> list[str] {
    return links_report(item, blockers(item), f"Nothing is holding '{item.name}' up.");
}

impl impact_report(item: Item) -> list[str] {
    return links_report(item, impact(item), f"Nothing moves if '{item.name}' slips.");
}

impl unowned_report(item: Item) -> list[str] {
    found = unowned(item);
    if found is None {
        return [f"Every open task '{item.name}' waits on has a lead."];
    }
    return [link_line(found)];
}

impl ready_line(item: Item) -> str {
    people = [f"{j.role.value} {j.person.name}" for j in item.jobs() if j.role != Role.HELPER];
    gaps = [
        f"mind the gap of {days(w.gap)} after '{[w -->][0].name}'"
        for w in [edge item ->:Waits:->]
        if w.gap > 0
    ];
    return f"{item.name}  "
        f"({'; '.join([item.kind(), listed(people) if people else 'no lead'] + gaps)})";
}

impl ready_report(plan: Plan) -> list[str] {
    return [ready_line(i) for i in ready(plan)] or ["No open item could start today."];
}

impl dated_line(dated: Dated) -> str {
    room = "no room to slip" if dated.room == 0 else f"{days(dated.room)} of room";
    mark = "*" if dated.room == 0 else " ";
    return f"{mark} {dated.start}  {dated.finish}  {dated.item.name}  ({dated.item.kind()}; {room})";
}

impl schedule_report(plan: Plan, longer: Item | None, extra: int) -> list[str] {
    planned = schedule(plan);
    if not planned.items {
        return ["The plan has no open items."];
    }
    shown = schedule(plan, longer, extra) if longer is not None else planned;
    lines = [f"If '{longer.name}' takes {extra} more working day{'' if extra == 1 else 's'}:"]
        if longer is not None
        else [];
    lines += ["  start       finish      item"] + [dated_line(d) for d in shown.items];
    lines.append("* is on the longest chain: it has no room to slip.");
    lines.append(f"The project finishes on {shown.finish}.");
    if longer is not None {
        moved = shown.length - planned.length;
        lines.append(
            f"That is {days(moved)} later than {planned.finish}."
                if moved > 0
                else "The project finish moves 0 working days.",
        );
    }
    return lines;
}
