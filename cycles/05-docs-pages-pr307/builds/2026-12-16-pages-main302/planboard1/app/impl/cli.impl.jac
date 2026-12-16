impl command(
    sub: any, called: str, common: argparse.ArgumentParser, summary: str, details: str
) -> argparse.ArgumentParser {
    made: argparse.ArgumentParser = sub.add_parser(
        called, parents=[common], help=summary, description=details
    );
    return made;
}

impl make_parser -> argparse.ArgumentParser {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file", default=argparse.SUPPRESS, help="the plan file (default: plan.json here)"
    );
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and answer questions about it: what holds an item up, "
            "what slips if an item slips, and when the project can finish. The plan is plan.json "
            "in this folder, or the file --file names.",
        epilog="Run `planboard COMMAND --help` for one command. Exit status: 0 when it worked, 1 "
            "when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    p.add_argument("--file", default="plan.json", help="the plan file (default: plan.json here)");
    sub = p.add_subparsers(dest="cmd", metavar="COMMAND", required=True);
    s = command(
        sub,
        "init",
        common,
        "start an empty plan",
        "Start an empty plan with a project name and a start date.",
    );
    s.add_argument("project", help="the project's name");
    s.add_argument("--start", required=True, help="the start date, YYYY-MM-DD");
    s.add_argument("--force", action="store_true", help="replace a plan that is there");
    s = command(sub, "add-person", common, "add a person", "Add a person to the plan.");
    s.add_argument("name");
    s = command(sub, "add-team", common, "add a team", "Add a team to the plan.");
    s.add_argument("name");
    s = command(
        sub,
        "join",
        common,
        "put a person in a team",
        "Put a person in a team. A person can be in several teams.",
    );
    s.add_argument("person");
    s.add_argument("team");
    s = command(
        sub,
        "add-task",
        common,
        "add a task with an estimate",
        "Add a task that takes DAYS working days.",
    );
    s.add_argument("name");
    s.add_argument("days", type=int, help="the estimate in working days");
    s = command(
        sub,
        "add-approval",
        common,
        "add an approval and its approver",
        "Add an approval: it takes 1 working day, has exactly one approver and no estimate.",
    );
    s.add_argument("name");
    s.add_argument("approver", help="the person who approves");
    s = command(
        sub,
        "add-milestone",
        common,
        "add a milestone",
        "Add a milestone: it takes no time, has nobody on it, and is done as soon as everything it "
        "waits for is done.",
    );
    s.add_argument("name");
    s = command(
        sub,
        "done",
        common,
        "mark a task or an approval done",
        "Mark a task or an approval done. A milestone cannot be marked by hand.",
    );
    s.add_argument("item");
    s = command(
        sub,
        "assign",
        common,
        "put a person on a task",
        "Put a person on a task as its lead (one at most) or as a helper (any number).",
    );
    s.add_argument("item", help="the task");
    s.add_argument("person");
    role = s.add_mutually_exclusive_group(required=True);
    role.add_argument("--lead", action="store_true", help="as the task's lead");
    role.add_argument("--helper", action="store_true", help="as a helper");
    s = command(
        sub,
        "wait",
        common,
        "say that one item waits for another",
        "Say that ITEM cannot start until ON is done, with an optional gap in working days after "
        "ON finishes and a reason. A wait that would make a loop is refused.",
    );
    s.add_argument("item", help="the item that waits");
    s.add_argument("on", help="the item it waits for");
    s.add_argument(
        "--gap",
        type=int,
        default=0,
        help="working days between ON finishing and ITEM starting (default 0)",
    );
    s.add_argument("--reason", default="", help="why, as in \"needs 2 days to cure\"");
    s = command(
        sub, "holiday", common, "add a holiday", "Add a holiday: a date that is not a working day."
    );
    s.add_argument("day", help="the date, YYYY-MM-DD");
    command(
        sub,
        "items",
        common,
        "list the items",
        "List every item, one a line: kind, length, status and who is on it.",
    );
    command(sub, "people", common, "list the people", "List every person and their teams.");
    command(sub, "teams", common, "list the teams", "List every team and its members.");
    s = command(
        sub,
        "show",
        common,
        "show one item",
        "Show an item: kind, status, who is on it, what it waits for directly and what waits for "
        "it directly, with each gap and reason.",
    );
    s.add_argument("item");
    s = command(
        sub,
        "person",
        common,
        "show one person",
        "Show a person: their teams, and their open items with their role on each.",
    );
    s.add_argument("name");
    s = command(
        sub,
        "team",
        common,
        "show one team",
        "Show a team: its members, and how many open items each one leads.",
    );
    s.add_argument("name");
    s = command(
        sub,
        "blocked-by",
        common,
        "what has to finish before an item can start",
        "Everything that has to finish before ITEM can start, however far back, nearest first, "
        "with how many steps away each one is.",
    );
    s.add_argument("item");
    s = command(
        sub,
        "impact",
        common,
        "what moves if an item slips",
        "Everything that moves if ITEM slips, however far forward, nearest first, with how many "
        "steps away each one is.",
    );
    s.add_argument("item");
    command(
        sub,
        "ready",
        common,
        "the open items that could start today",
        "The open tasks and approvals that could start today, because everything they wait for is "
        "done.",
    );
    s = command(
        sub,
        "schedule",
        common,
        "the earliest dates of every open item",
        "The earliest start and finish of every open item, from the project's start date, the "
        "estimates, the gaps and the working days (Monday to Friday, less the plan's holidays), "
        "and the date the project finishes. Items marked * are on the longest chain: they have no "
        "room to slip. Slack is how many working days an item can slip without moving the finish.",
    );
    s.add_argument(
        "--if",
        dest="slip",
        metavar="ITEM+N",
        help="as if ITEM took N more working days, and how far the finish moves",
    );
    s = command(
        sub,
        "unowned",
        common,
        "the nearest item an item waits on that has no lead",
        "The nearest item that ITEM waits on, directly or not, that is open and has nobody in "
        "charge: a task with no lead, or an approval with no approver. Milestones are passed "
        "through.",
    );
    s.add_argument("item");
    command(
        sub,
        "check",
        common,
        "report every problem in a plan file",
        "Read the plan file, edited by hand or not, and report every problem, one a line: loops, "
        "approvals with no approver or with an estimate, milestones with people, names that do not "
        "exist, and values of the wrong kind. Exit status 1 when there is any. Other commands "
        "refuse to change a plan that has problems, and warn when they only read it.",
    );
    return p;
}

impl check_name(called: str) -> str {
    if not re.match(NAME_RE, called) {
        raise UsageError(
            f"'{called}' is not a usable name: use letters, digits, '_', '.' and '-', starting "
            f"with a letter or digit",
        );
    }
    return called;
}

impl check_day(text: str) -> str {
    try {
        return date.fromisoformat(text).isoformat();
    } except ValueError {
        raise UsageError(f"'{text}' is not a date: write it as YYYY-MM-DD");
    }
}

impl check_count(n: int, what: str) -> int {
    if n < 0 {
        raise UsageError(f"{what} cannot be negative");
    }
    return n;
}
