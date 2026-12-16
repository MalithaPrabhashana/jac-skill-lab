impl dispatch(args: any, s: Session) {
    name: str = args.command;
    match name {
        case "info":
            cmd_info(s);
        case "add-person":
            cmd_add_person(args, s);
        case "add-team":
            cmd_add_team(args, s);
        case "join":
            cmd_join(args, s);
        case "leave":
            cmd_leave(args, s);
        case "add-task":
            cmd_add_task(args, s);
        case "add-approval":
            cmd_add_approval(args, s);
        case "add-milestone":
            cmd_add_milestone(args, s);
        case "done":
            cmd_done(args, s);
        case "reopen":
            cmd_reopen(args, s);
        case "items":
            cmd_items(s);
        case "people":
            cmd_people(s);
        case "teams":
            cmd_teams(s);
        case "show":
            cmd_show(args, s);
        case "assign":
            cmd_assign(args, s);
        case "unassign":
            cmd_unassign(args, s);
        case "approver":
            cmd_approver(args, s);
        case "wait":
            cmd_wait(args, s);
        case "unwait":
            cmd_unwait(args, s);
        case "person":
            cmd_person(args, s);
        case "team":
            cmd_team(args, s);
        case "blocked-by":
            cmd_blocked_by(args, s);
        case "impact":
            cmd_impact(args, s);
        case "ready":
            cmd_ready(s);
        case "unowned":
            cmd_unowned(args, s);
        case "schedule":
            cmd_schedule(args, s);
        case "check":
            cmd_check(s);
        case "add-holiday":
            cmd_add_holiday(args, s);
        case "remove-holiday":
            cmd_remove_holiday(args, s);
        case _:
            raise UsageError(f"unknown command '{name}'");
    }
}

impl run_cli(argv: list[str], out: list[str], err: list[str]) -> int {
    parser = build_parser();
    args: any = None;
    try {
        args = parser.parse_args(argv);
    } except SystemExit as e {
        code: int = e.code if isinstance(e.code, int) else 2;
        return code;
    }
    name: str = args.command;
    path: str = args.file;
    s = Session(path=path, out=out);
    try {
        if name == "init" {
            cmd_init(args, s);
            return 0;
        }
        s.problems = load_plan(path);
        changes = name in CHANGES;
        if changes and any([p.lossy for p in s.problems]) {
            raise PlanError(
                f"{path} has problems that saving it would lose, so it is left as it is: run "
                f"`planboard check` to see them, and fix them in the file",
            );
        }
        dispatch(args, s);
        err.extend(s.notes);
        if changes {
            save_plan(path);
            s.problems = load_plan(path);
        }
        if name != "check" {
            count = len(s.problems) + len(find_loops());
            if count {
                err.append(
                    f"planboard: warning: {path} has {count} problem(s): run `planboard check` to "
                    f"see them",
                );
            }
        }
    } except PlanError as e {
        err.append(f"planboard: {e}");
        return 1;
    } except UsageError as e {
        err.append(f"planboard {name}: error: {e}");
        return 2;
    }
    return s.status;
}
