impl plan_file(ns: any) -> str {
    path: str = ns.file;
    return path;
}

impl changed(path: str, out: list[str], line: str) {
    write_plan(path);
    out.append(line);
}

impl run_command(ns: any, out: list[str], err: list[str]) -> int {
    cmd: str = ns.cmd;
    path = plan_file(ns);
    if cmd == "init" {
        if os.path.exists(path) and not ns.force {
            raise PlanError(f"there is a plan at {path} already: use --force to replace it");
        }
        proj = new_plan(ns.project, check_day(ns.start));
        changed(path, out, f"started plan '{proj.name}' at {path}, starting {proj.start}");
        return 0;
    }
    data = read_raw(path);
    problems = check_plan(data);
    if cmd == "check" {
        if not problems {
            out.append(f"{path}: no problems found");
            return 0;
        }
        out.extend(problems);
        err.append(f"planboard: {path} has {plural(len(problems), 'problem')}");
        return 1;
    }
    if problems and cmd in CHANGES {
        raise PlanError(
            f"{path} has {plural(len(problems), 'problem')}, so it is left as it is: run "
            f"`planboard check` to see them, and fix the file first",
        );
    }
    if problems {
        err.append(
            f"planboard: warning: {path} has {plural(len(problems), 'problem')}: run `planboard "
            f"check` to see them",
        );
    }
    build_plan(data);
    if cmd == "add-person" {
        p = add_person(check_name(ns.name));
        changed(path, out, f"added person {p.name}");
    } elif cmd == "add-team" {
        t = add_team(check_name(ns.name));
        changed(path, out, f"added team {t.name}");
    } elif cmd == "join" {
        p = person_named(ns.person);
        t = team_named(ns.team);
        if join_team(p, t) {
            changed(path, out, f"{p.name} is now in {t.name}");
        } else {
            out.append(f"{p.name} is in {t.name} already");
        }
    } elif cmd == "add-task" {
        tk = add_task(check_name(ns.name), check_count(ns.days, "an estimate"));
        changed(path, out, f"added task {tk.name}, {plural(tk.estimate, 'working day')}");
    } elif cmd == "add-approval" {
        called = check_name(ns.name);
        a = add_approval(called, person_named(ns.approver));
        changed(path, out, f"added approval {a.name}, approved by {ns.approver}");
    } elif cmd == "add-milestone" {
        m = add_milestone(check_name(ns.name));
        changed(path, out, f"added milestone {m.name}");
    } elif cmd == "done" {
        it = item_named(ns.item);
        mark_done(it);
        changed(path, out, f"{it.name} is done");
    } elif cmd == "assign" {
        it = item_named(ns.item);
        p = person_named(ns.person);
        as_lead: bool = ns.lead;
        assign(it, p, as_lead);
        changed(path, out, f"{p.name} is {'the lead' if as_lead else 'a helper'} on {it.name}");
    } elif cmd == "wait" {
        it = item_named(ns.item);
        on = item_named(ns.on);
        gap = check_count(ns.gap, "a gap");
        cycle = loop_if_waits(it, on);
        if cycle {
            raise PlanError(
                f"refused: if {it.name} waited for {on.name}, the plan would loop: "
                f"{loop_text(cycle)}",
            );
        }
        add_wait(it, on, gap, ns.reason);
        changed(
            path,
            out,
            f"{it.name} now waits for {on.name}"
                + (f", gap {plural(gap, 'working day')}" if gap else ""),
        );
    } elif cmd == "holiday" {
        day = check_day(ns.day);
        if add_holiday(day) {
            changed(path, out, f"{day} is a holiday");
        } else {
            out.append(f"{day} is a holiday already");
        }
    } elif cmd == "items" {
        out.extend(list_items());
    } elif cmd == "people" {
        out.extend(list_people());
    } elif cmd == "teams" {
        out.extend(list_teams());
    } elif cmd == "show" {
        out.extend(show_item(item_named(ns.item)));
    } elif cmd == "person" {
        out.extend(show_person(person_named(ns.name)));
    } elif cmd == "team" {
        out.extend(show_team(team_named(ns.name)));
    } elif cmd == "blocked-by" {
        it = item_named(ns.item);
        out.extend(step_lines(blocked_by(it), f"nothing: {it.name} waits for no item"));
    } elif cmd == "impact" {
        it = item_named(ns.item);
        out.extend(step_lines(impact(it), f"nothing: no item waits for {it.name}"));
    } elif cmd == "ready" {
        out.extend(ready_lines(ready_items()));
    } elif cmd == "schedule" {
        base = plan_schedule({});
        if ns.slip is None {
            out.extend(schedule_lines(base));
            return 0;
        }
        (called, more) = parse_slip(ns.slip);
        it = item_named(called);
        if is_done(it) {
            raise PlanError(f"{it.name} is done: it cannot slip");
        }
        out.extend(slip_lines(base, plan_schedule({it.name: more}), it.name, more));
    } elif cmd == "unowned" {
        it = item_named(ns.item);
        found = first_unowned(it);
        if found is None {
            out.append(f"nothing: every open item {it.name} waits on has someone in charge");
        } else {
            out.append(unowned_line(found));
        }
    }
    return 0;
}

impl run(argv: list[str], out: list[str], err: list[str]) -> int {
    parser = make_parser();
    try {
        ns = parser.parse_args(argv);
        return run_command(ns, out, err);
    } except SystemExit as stop {
        return stop.code if isinstance(stop.code, int) else 0;
    } except UsageError as e {
        err.append(f"planboard: error: {e}");
        return 2;
    } except PlanError as e {
        err.append(f"planboard: {e}");
        return 1;
    } except OSError as e {
        err.append(f"planboard: {e}");
        return 1;
    }
}

impl parse_slip(text: str) -> tuple[str, int] {
    (called, plus, more) = text.rpartition("+");
    if not plus or not called or not more.isdigit() {
        raise UsageError(f"'{text}' is not ITEM+N: write it as, say, design+3");
    }
    return (called, int(more));
}
