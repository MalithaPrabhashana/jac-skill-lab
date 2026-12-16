def width(names: list[str]) -> int {
    w = 0;
    for n in names {
        w = max(w, len(n));
    }
    return w;
}

def who_line(it: Item) -> str {
    if isinstance(it, Task) {
        lead = lead_of(it);
        parts: list[str] = [f"lead {lead.name}" if lead is not None else "no lead"];
        helpers = helpers_of(it);
        if helpers {
            parts.append("helpers " + ", ".join([h.name for h in helpers]));
        }
        return "; ".join(parts);
    }
    if isinstance(it, Approval) {
        approver = approver_of(it);
        return f"approver {approver.name}" if approver is not None else "no approver";
    }
    return "";
}

def link_line(link: Link, w: int) -> str {
    line = f"  {link.other.name:<{w}}  {link.other.kind():<9}  {status(link.other)}";
    notes: list[str] = [];
    if link.gap {
        notes.append(f"gap {days(link.gap)}");
    }
    if link.reason {
        notes.append(f"\"{link.reason}\"");
    }
    if notes {
        line += "  (" + ", ".join(notes) + ")";
    }
    return line;
}

impl days(n: int) -> str {
    return f"{n} working day" if n == 1 else f"{n} working days";
}

impl status(it: Item) -> str {
    return "done" if is_done(it) else "open";
}

impl item_line(it: Item) -> str {
    w = width([i.name for i in items()]);
    size = f"{it.duration()}d";
    line = f"{it.name:<{w}}  {it.kind():<9}  {size:>4}  {status(it)}";
    who = who_line(it);
    if who {
        line += f"  {who}";
    }
    if it.title {
        line += f"  - {it.title}";
    }
    return line;
}

impl list_items -> list[str] {
    found = items();
    if not found {
        return ["no items yet: add one with `planboard add task|approval|milestone`"];
    }
    return [item_line(it) for it in found];
}

impl list_people -> list[str] {
    found = people();
    if not found {
        return ["no people yet: add one with `planboard add person NAME`"];
    }
    w = width([p.name for p in found]);
    lines: list[str] = [];
    for p in found {
        groups = [t.name for t in teams_of(p)];
        line = f"{p.name:<{w}}  " + ("teams " + ", ".join(groups) if groups else "no team");
        lines.append(line);
    }
    return lines;
}

impl list_teams -> list[str] {
    found = teams();
    if not found {
        return ["no teams yet: add one with `planboard add team NAME`"];
    }
    w = width([t.name for t in found]);
    lines: list[str] = [];
    for t in found {
        names = [m.name for m in members(t)];
        lines.append(f"{t.name:<{w}}  " + (", ".join(names) if names else "no members"));
    }
    return lines;
}

impl show_item(it: Item) -> list[str] {
    lines: list[str] = [f"{it.name} ({it.kind()})"];
    if it.title {
        lines.append(f"  title:     {it.title}");
    }
    if isinstance(it, Task) {
        lines.append(f"  estimate:  {days(it.estimate)}");
    } elif isinstance(it, Approval) {
        lines.append("  takes:     1 working day");
    } else {
        lines.append("  takes:     no time; done when everything it waits for is done");
    }
    lines.append(f"  status:    {status(it)}");
    if isinstance(it, Task) {
        lead = lead_of(it);
        lines.append(f"  lead:      {lead.name if lead is not None else '(none)'}");
        helpers = helpers_of(it);
        lines.append(
            "  helpers:   " + (", ".join([h.name for h in helpers]) if helpers else "(none)")
        );
    } elif isinstance(it, Approval) {
        approver = approver_of(it);
        lines.append(f"  approver:  {approver.name if approver is not None else '(none)'}");
    }
    before = waits_for(it);
    lines.append(f"waits for ({len(before)}):");
    w = width([l.other.name for l in before + waited_by(it)]);
    for link in before {
        lines.append(link_line(link, w));
    }
    after = waited_by(it);
    lines.append(f"waited on by ({len(after)}):");
    for link in after {
        lines.append(link_line(link, w));
    }
    return lines;
}

impl show_person(who: Person) -> list[str] {
    lines: list[str] = [who.name];
    groups = [t.name for t in teams_of(who)];
    lines.append("teams: " + (", ".join(groups) if groups else "(none)"));
    open_roles = [r for r in roles_of(who) if is_open(r.item)];
    lines.append(f"open items ({len(open_roles)}):");
    w = width([r.item.name for r in open_roles]);
    for r in open_roles {
        lines.append(f"  {r.item.name:<{w}}  {r.item.kind():<9}  {r.role}");
    }
    return lines;
}

impl show_team(group: Team) -> list[str] {
    lines: list[str] = [group.name];
    found = members(group);
    lines.append(f"members ({len(found)}):");
    w = width([m.name for m in found]);
    for m in found {
        n = len([r for r in roles_of(m) if r.role != "helper" and is_open(r.item)]);
        lines.append(f"  {m.name:<{w}}  leads {n} open item{'' if n == 1 else 's'}");
    }
    return lines;
}

def step_lines(found: list[Step]) -> list[str] {
    w = width([s.item.name for s in found]);
    lines: list[str] = [];
    for s in found {
        away = f"{s.steps} step" if s.steps == 1 else f"{s.steps} steps";
        line = f"  {away:>8}  {s.item.name:<{w}}  {s.item.kind():<9}  {status(s.item)}";
        who = who_line(s.item);
        if who {
            line += f"  {who}";
        }
        lines.append(line);
    }
    return lines;
}

impl show_blocked(it: Item) -> list[str] {
    found = blocked_by(it);
    if not found {
        return [f"nothing holds {it.name} up: it waits for no item"];
    }
    still = len([s for s in found if is_open(s.item)]);
    head = f"{it.name} waits on {len(found)} item{'' if len(found) == 1 else 's'} ({still} open), "
        f"nearest first:";
    return [head] + step_lines(found);
}

impl show_impact(it: Item) -> list[str] {
    if is_done(it) {
        return [f"{it.name} is done: nothing moves if it slips"];
    }
    found = impact(it);
    if not found {
        return [f"nothing moves if {it.name} slips: no open item waits on it"];
    }
    head = f"if {it.name} slips, {len(found)} open "
        f"item{' moves' if len(found) == 1 else 's move'}, nearest first:";
    return [head] + step_lines(found);
}

impl show_ready -> list[str] {
    found = ready();
    if not found {
        if all([is_done(it) for it in items()]) {
            return ["nothing is left to start: every item is done"];
        }
        return ["nothing can start today: every open item waits for something open"];
    }
    w = width([it.name for it in found]);
    lines: list[str] = [
        f"{len(found)} item{' is' if len(found) == 1 else 's are'} ready to start:",
    ];
    for it in found {
        line = f"  {it.name:<{w}}  {it.kind():<9}  {it.duration()}d";
        who = who_line(it);
        if who {
            line += f"  {who}";
        }
        lines.append(line);
    }
    return lines;
}

impl show_unowned(it: Item) -> list[str] {
    found = unowned(it);
    if found is None and not waits_for(it) {
        return [f"{it.name} waits for no item"];
    }
    if found is None {
        return [f"every open task {it.name} waits on has a lead"];
    }
    away = f"{found.steps} step" if found.steps == 1 else f"{found.steps} steps";
    return [
        f"{found.item.name} ({found.item.kind()}, {away} back) is the nearest open item {it.name} "
        f"waits on with no lead",
    ];
}

def when(d: date) -> str {
    return d.strftime("%a %Y-%m-%d");
}

def table(plan: Schedule) -> list[str] {
    w = max(width([s.item.name for s in plan.slots]), 4);
    lines: list[str] = [
        f"  {'item':<{w}}  {'kind':<9}  days  {'start':<14}  {'finish':<14}  slack",
    ];
    for s in plan.slots {
        mark = "  *" if s.critical() else "";
        lines.append(
            f"  {s.item.name:<{w}}  {s.item.kind():<9}  {s.length:>4}  {when(plan.start_date(s))}  "
            f"{when(plan.finish_date(s))}  {s.slack():>5}{mark}",
        );
    }
    return lines;
}

impl show_schedule -> list[str] {
    plan = schedule();
    head = project();
    lines: list[str] = [
        f"{head.name}: work starts {when(plan.cal.day(0))}, Monday to Friday"
            + (
                f", less {len(head.holidays)} holiday{'' if len(head.holidays) == 1 else 's'}"
                    if head.holidays
                    else ""
            ),
    ];
    if not plan.slots {
        lines.append("every item is done: nothing is left to schedule");
        return lines;
    }
    lines.extend(table(plan));
    lines.append(f"project finishes {when(plan.end_date())}, after {days(plan.finish)}");
    lines.append("* on the longest chain: no room to slip (slack is in working days)");
    return lines;
}

impl show_what_if(name: str, more: int) -> list[str] {
    (before, after) = what_if(name, more);
    lines: list[str] = [f"as if {name} took {more} more working day{'' if more == 1 else 's'}:"];
    lines.extend(table(after));
    moved = after.finish - before.finish;
    was = before.end_date();
    now = after.end_date();
    if moved == 0 {
        lines.append(
            f"project still finishes {when(now)}: the extra time fits in {name}'s room to slip, so "
            f"the finish moves 0 working days",
        );
    } else {
        lines.append(
            f"project finishes {when(now)} instead of {when(was)}: {days(moved)} later "
            f"({(now - was).days} calendar day{'' if (now - was).days == 1 else 's'})",
        );
    }
    lines.append("* on the longest chain: no room to slip (slack is in working days)");
    return lines;
}
