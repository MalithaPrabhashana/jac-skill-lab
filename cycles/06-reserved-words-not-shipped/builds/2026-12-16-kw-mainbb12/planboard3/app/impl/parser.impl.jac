impl whole_days(text: str) -> int {
    try {
        n = int(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a whole number of working days");
    }
    if n < 0 {
        raise argparse.ArgumentTypeError(f"'{text}' is less than 0 working days");
    }
    return n;
}

impl some_days(text: str) -> int {
    n = whole_days(text);
    if n < 1 {
        raise argparse.ArgumentTypeError("an estimate is at least 1 working day");
    }
    return n;
}

impl a_date(text: str) -> str {
    try {
        date.fromisoformat(text);
    } except ValueError {
        raise argparse.ArgumentTypeError(f"'{text}' is not a date like 2026-01-05");
    }
    return text;
}

impl a_name(text: str) -> str {
    if not text.strip() {
        raise argparse.ArgumentTypeError("a name cannot be empty");
    }
    return text.strip();
}

impl command(sub: any, common: any, name: str, summary: str, about: str) -> any {
    return sub.add_parser(name, help=summary, description=about, parents=[common]);
}

impl build_parser -> any {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        metavar="PATH",
        default=argparse.SUPPRESS,
        help="the plan file to use (default: plan.json in the current folder)",
    );
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Planboard keeps a project plan in a JSON file and answers questions about "
            "it:\n"
            "what holds an item up, what slips if it slips, and when the project can finish.",
        epilog="Run `planboard COMMAND --help` for what one command does.\n\n"
            "Exit status: 0 when it worked, 1 when the plan or a name is wrong,\n"
            "2 when the command line is wrong.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    );
    p.add_argument(
        "--file",
        metavar="PATH",
        default="plan.json",
        help="the plan file to use (default: plan.json in the current folder)",
    );
    sub = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    sub.required = True;
    c = command(
        sub,
        common,
        "init",
        "start an empty plan",
        "Start an empty plan with a project name and a start date. Refuses to replace a plan file "
        "that is there unless given --force.",
    );
    c.add_argument("project", type=a_name, help="the project's name");
    c.add_argument(
        "--start", type=a_date, required=True, help="the first day of work, as YYYY-MM-DD"
    );
    c.add_argument("--force", action="store_true", help="replace a plan file that is there");
    command(
        sub,
        common,
        "info",
        "show the project, its start date and its holidays",
        "Show the project's name, start date, holidays and how many items, people and teams it has.",
    );
    c = command(sub, common, "add-person", "add a person", "Add a person to the plan.");
    c.add_argument("name", type=a_name, help="the person's name");
    c = command(sub, common, "add-team", "add a team", "Add a team to the plan.");
    c.add_argument("name", type=a_name, help="the team's name");
    c = command(
        sub,
        common,
        "join",
        "put a person in a team",
        "Put a person in a team. A person can be in several teams.",
    );
    c.add_argument("person", help="the person");
    c.add_argument("team", help="the team");
    c = command(
        sub, common, "leave", "take a person out of a team", "Take a person out of a team."
    );
    c.add_argument("person", help="the person");
    c.add_argument("team", help="the team");
    c = command(
        sub,
        common,
        "add-task",
        "add a task",
        "Add a task: work that takes an estimated number of working days.",
    );
    c.add_argument("name", type=a_name, help="the task's name");
    c.add_argument(
        "--estimate",
        type=some_days,
        required=True,
        metavar="DAYS",
        help="how many working days it takes (1 or more)",
    );
    c = command(
        sub,
        common,
        "add-approval",
        "add an approval",
        "Add an approval: it always takes 1 working day and has exactly one approver.",
    );
    c.add_argument("name", type=a_name, help="the approval's name");
    c.add_argument("--approver", required=True, metavar="PERSON", help="who approves it");
    c = command(
        sub,
        common,
        "add-milestone",
        "add a milestone",
        "Add a milestone: it takes no time, has nobody assigned, and is done as soon as everything "
        "it waits for is done.",
    );
    c.add_argument("name", type=a_name, help="the milestone's name");
    c = command(
        sub,
        common,
        "done",
        "mark a task or an approval done",
        "Mark a task or an approval done. A milestone cannot be marked: it is done when everything "
        "it waits for is done.",
    );
    c.add_argument("item", help="the item");
    c = command(
        sub,
        common,
        "reopen",
        "mark a done task or approval open again",
        "Mark a done task or approval open again.",
    );
    c.add_argument("item", help="the item");
    command(
        sub,
        common,
        "items",
        "list the work items",
        "List every work item, one a line: its kind, length, state and who is on it.",
    );
    command(
        sub, common, "people", "list the people", "List every person, one a line, with their teams."
    );
    command(
        sub, common, "teams", "list the teams", "List every team, one a line, with its members."
    );
    c = command(
        sub,
        common,
        "show",
        "show one item with everything known about it",
        "Show one item: its kind, length and state, who is on it, what it waits for directly and "
        "what waits for it directly, each with gap and reason.",
    );
    c.add_argument("item", help="the item");
    c = command(
        sub,
        common,
        "assign",
        "put a person on a task as its lead or a helper",
        "Put a person on a task as its lead or as a helper. A task has one lead at most, so a new "
        "lead replaces the old one; it may have any number of helpers.",
    );
    c.add_argument("item", help="the task");
    c.add_argument("person", help="the person");
    c.add_argument(
        "--as",
        dest="role",
        choices=["lead", "helper"],
        default="lead",
        help="the person's role on the task (default: lead)",
    );
    c = command(
        sub,
        common,
        "unassign",
        "take a person off a task",
        "Take a person off a task, as lead or helper.",
    );
    c.add_argument("item", help="the task");
    c.add_argument("person", help="the person");
    c = command(
        sub,
        common,
        "approver",
        "name the one approver of an approval",
        "Name the one approver of an approval, in place of the one it has.",
    );
    c.add_argument("item", help="the approval");
    c.add_argument("person", help="the person who approves it");
    c = command(
        sub,
        common,
        "wait",
        "say that one item waits for another",
        "Say that ITEM waits for ON: ITEM cannot start until ON is done, and then not until GAP "
        "more working days have passed. Saying it again changes the gap and the reason. A wait "
        "that would make a loop is refused.",
    );
    c.add_argument("item", help="the item that waits");
    c.add_argument("on", help="the item it waits for");
    c.add_argument(
        "--gap",
        type=whole_days,
        default=0,
        metavar="DAYS",
        help="working days that must pass after ON is done (default: 0)",
    );
    c.add_argument(
        "--reason",
        default="",
        metavar="TEXT",
        help="why it waits, such as \"needs 2 days to cure\"",
    );
    c = command(
        sub,
        common,
        "unwait",
        "say that an item no longer waits for another",
        "Take away the wait of ITEM for ON.",
    );
    c.add_argument("item", help="the item that waits");
    c.add_argument("on", help="the item it waits for");
    c = command(
        sub,
        common,
        "person",
        "show a person: their teams and open items",
        "Show a person: the teams they are in, and their open items with their role on each.",
    );
    c.add_argument("name", help="the person");
    c = command(
        sub,
        common,
        "team",
        "show a team: its members and what they lead",
        "Show a team: its members, and how many open items each one leads.",
    );
    c.add_argument("name", help="the team");
    c = command(
        sub,
        common,
        "blocked-by",
        "everything that has to finish before an item can start",
        "List everything that has to finish before ITEM can start, however far back, nearest "
        "first, one a line, each with how many steps of waiting away it is.",
    );
    c.add_argument("item", help="the item");
    c = command(
        sub,
        common,
        "impact",
        "everything that moves if an item slips",
        "List everything that moves if ITEM slips, however far forward, nearest first, one a line, "
        "each with how many steps of waiting away it is.",
    );
    c.add_argument("item", help="the item");
    command(
        sub,
        common,
        "ready",
        "the open items that could start today",
        "List the open items that could start today, because everything they wait for is done.",
    );
    c = command(
        sub,
        common,
        "unowned",
        "the nearest open item an item waits on that has no lead",
        "Find the nearest item that ITEM waits on, directly or not, that is open and has no lead "
        "(or, for an approval, no approver). It stops at the first one found.",
    );
    c.add_argument("item", help="the item");
    c = command(
        sub,
        common,
        "schedule",
        "when every open item can start and finish, and when the project ends",
        "Show the earliest start and finish date of every open item, given the project's start "
        "date, the estimates, the gaps and the calendar (Monday to Friday, minus the plan's "
        "holidays), and the date the project finishes. Items on the longest chain, with no room to "
        "slip, are marked with *. Done items are taken as finished before the project starts.",
    );
    c.add_argument(
        "--if",
        dest="slip",
        type=a_slip,
        default=None,
        metavar="ITEM+N",
        help="schedule as if ITEM took N more working days, and say how far the project finish "
            "moves",
    );
    c = command(
        sub,
        common,
        "add-holiday",
        "add a holiday: a weekday nobody works",
        "Add a holiday to the plan's calendar: a date that is not a working day.",
    );
    c.add_argument("date", type=a_date, help="the date, as YYYY-MM-DD");
    c = command(
        sub,
        common,
        "remove-holiday",
        "take a holiday out of the calendar",
        "Take a holiday out of the plan's calendar.",
    );
    c.add_argument("date", type=a_date, help="the date, as YYYY-MM-DD");
    command(
        sub,
        common,
        "check",
        "report every problem in a plan file edited by hand",
        "Read the plan file and report every problem in it, one a line: loops of waits, approvals "
        "with no approver or with an estimate, milestones with people or marked done, names that "
        "do not exist, and values of the wrong kind. Exits 1 when there is a problem.",
    );
    return p;
}

impl a_slip(text: str) -> str {
    (name, plus, more) = text.rpartition("+");
    if not plus or not name.strip() {
        raise argparse.ArgumentTypeError(f"'{text}' should be ITEM+N, such as pour+2");
    }
    try {
        n = int(more);
    } except ValueError {
        raise argparse.ArgumentTypeError(
            f"'{text}' should be ITEM+N, where N is a whole number of working days"
        );
    }
    if n < 1 {
        raise argparse.ArgumentTypeError(f"'{text}': N should be 1 or more working days");
    }
    return f"{name.strip()}+{n}";
}
