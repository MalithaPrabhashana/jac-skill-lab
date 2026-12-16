impl slip_arg(text: str) -> tuple[str, int] {
    (called, plus, amount) = text.rpartition("+");
    if plus == "" or called == "" {
        raise argparse.ArgumentTypeError(f"wants ITEM+N, such as build+3, not '{text}'");
    }
    try {
        n = int(amount);
    } except ValueError {
        raise argparse.ArgumentTypeError(
            f"wants ITEM+N with N a whole number of working days, not '{text}'"
        );
    }
    if n < 0 {
        raise argparse.ArgumentTypeError(f"wants N to be 0 or more working days, not {n}");
    }
    return (called, n);
}

impl command(
    subs: any, common: argparse.ArgumentParser, called: str, summary: str, about: str
) -> argparse.ArgumentParser {
    made: argparse.ArgumentParser = subs.add_parser(
        called, parents=[common], help=summary, description=about
    );
    return made;
}

impl build_parser -> argparse.ArgumentParser {
    common = argparse.ArgumentParser(add_help=False);
    common.add_argument(
        "--file",
        default=argparse.SUPPRESS,
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    p = argparse.ArgumentParser(
        prog="planboard",
        description="Keep a project plan and ask it questions: what holds an item up, what slips "
            "if it slips, and when the whole thing can finish. The plan is one JSON file, "
            "plan.json in the current folder unless --file names another.",
        epilog="Run `planboard COMMAND --help` for what one command takes. Exit status: 0 when it "
            "worked, 1 when the plan or a name is wrong, 2 when the command line is wrong.",
    );
    p.add_argument(
        "--file",
        default="plan.json",
        metavar="PATH",
        help="the plan file (default: plan.json in the current folder)",
    );
    subs = p.add_subparsers(dest="command", metavar="COMMAND", title="commands");
    c = command(
        subs,
        common,
        "init",
        "start an empty plan",
        "Start an empty plan with a project name and a start date. Refuses to overwrite a plan "
        "file that exists.",
    );
    c.add_argument("name", help="the project's name");
    c.add_argument(
        "--start", required=True, metavar="DATE", help="the first day of the project, YYYY-MM-DD"
    );
    c = command(subs, common, "add-person", "add a person", "Add a person to the plan.");
    c.add_argument("name", help="the person's name");
    c = command(subs, common, "add-team", "add a team", "Add a team to the plan.");
    c.add_argument("name", help="the team's name");
    c = command(
        subs,
        common,
        "join",
        "put a person in a team",
        "Put a person in a team. A person can be in several teams.",
    );
    c.add_argument("person");
    c.add_argument("team");
    c = command(
        subs, common, "leave", "take a person out of a team", "Take a person out of a team."
    );
    c.add_argument("person");
    c.add_argument("team");
    c = command(
        subs,
        common,
        "add-task",
        "add a task with an estimate",
        "Add a task: work that takes an estimated number of working days.",
    );
    c.add_argument("name", help="the task's name");
    c.add_argument(
        "--days", type=int, required=True, metavar="N", help="the estimate, in working days"
    );
    c = command(
        subs,
        common,
        "add-approval",
        "add an approval and its approver",
        "Add an approval: it always takes 1 working day, has exactly one approver and no estimate.",
    );
    c.add_argument("name", help="the approval's name");
    c.add_argument(
        "--approver", required=True, metavar="PERSON", help="the one person who approves it"
    );
    c = command(
        subs,
        common,
        "add-milestone",
        "add a milestone",
        "Add a milestone: it takes no time, has nobody on it, and is done as soon as everything it "
        "waits for is done.",
    );
    c.add_argument("name", help="the milestone's name");
    c = command(
        subs,
        common,
        "add-holiday",
        "add a day nobody works",
        "Add a holiday: a weekday that is not a working day.",
    );
    c.add_argument("day", metavar="DATE", help="the day, YYYY-MM-DD");
    c = command(
        subs,
        common,
        "done",
        "mark a task or an approval done",
        "Mark a task or an approval done. A milestone is never marked by hand: it is done when "
        "everything it waits for is.",
    );
    c.add_argument("item");
    c = command(
        subs,
        common,
        "list",
        "list items, people or teams",
        "List the plan's items, people or teams, one a line.",
    );
    c.add_argument("what", choices=["items", "people", "teams"], help="what to list");
    c = command(
        subs,
        common,
        "assign",
        "put a person on an item",
        "Put a person on a task as its lead (one at most) or as a helper (any number), or make a "
        "person an approval's approver in place of the one it has.",
    );
    c.add_argument("item");
    c.add_argument("person");
    c.add_argument(
        "--as",
        dest="role",
        required=True,
        choices=["lead", "helper", "approver"],
        help="the person's role on the item",
    );
    c = command(
        subs, common, "unassign", "take a person off an item", "Take a lead or a helper off a task."
    );
    c.add_argument("item");
    c.add_argument("person");
    c = command(
        subs,
        common,
        "wait",
        "make an item wait for another",
        "Say that ITEM cannot start until BEFORE is done, optionally GAP working days after it. A "
        "wait that would make a loop is refused, and the loop named.",
    );
    c.add_argument("item", help="the item that waits");
    c.add_argument("before", help="the item it waits for");
    c.add_argument(
        "--gap",
        type=int,
        default=0,
        metavar="N",
        help="working days between BEFORE finishing and ITEM starting (default 0)",
    );
    c.add_argument(
        "--reason", default="", metavar="TEXT", help="why, e.g. \"needs 2 days to cure\""
    );
    c = command(
        subs, common, "unwait", "remove a wait", "Say that ITEM no longer waits for BEFORE."
    );
    c.add_argument("item");
    c.add_argument("before");
    c = command(
        subs,
        common,
        "show",
        "show one item",
        "Show one item: its kind and state, who is on it, what it waits for directly and what "
        "waits for it directly, each with its gap and reason.",
    );
    c.add_argument("item");
    c = command(
        subs,
        common,
        "show-person",
        "show one person",
        "Show a person: their teams, and their open items with their role on each.",
    );
    c.add_argument("person");
    c = command(
        subs,
        common,
        "show-team",
        "show one team",
        "Show a team: its members, and how many open items each one leads.",
    );
    c.add_argument("team");
    c = command(
        subs,
        common,
        "blocked-by",
        "everything that must finish before an item",
        "List everything that has to finish before ITEM can start, however far back, nearest "
        "first, each with how many steps away it is.",
    );
    c.add_argument("item");
    c = command(
        subs,
        common,
        "impact",
        "everything that moves if an item slips",
        "List everything that moves if ITEM slips, however far forward, nearest first, each with "
        "how many steps away it is.",
    );
    c.add_argument("item");
    c = command(
        subs,
        common,
        "ready",
        "open items that could start today",
        "List the open tasks and approvals that could start today, because everything they wait "
        "for is done.",
    );
    c = command(
        subs,
        common,
        "unowned",
        "the nearest open item without a lead that an item waits on",
        "Find the nearest item that ITEM waits on, directly or not, that is open and has no lead "
        "(an approval's lead is its approver; a milestone has none and is passed over). Stops at "
        "the first one found.",
    );
    c.add_argument("item");
    c = command(
        subs,
        common,
        "schedule",
        "earliest dates of every open item, and the finish",
        "Show the earliest start and finish of every open item, from the project's start date, the "
        "estimates, the gaps and the calendar (Monday to Friday, less the plan's holidays), and "
        "the date the project finishes. Items marked * are on the longest chain: they have no room "
        "to slip. With --if ITEM+N, show the same as if ITEM took N more working days, and how far "
        "the finish moves.",
    );
    c.add_argument(
        "--if",
        dest="slip",
        default=None,
        metavar="ITEM+N",
        type=slip_arg,
        help="schedule as if ITEM took N more working days",
    );
    command(
        subs,
        common,
        "check",
        "report every problem in a plan file",
        "Read a plan file, perhaps edited by hand, and report every problem in it, one a line: "
        "loops, approvals with no approver or with an estimate, milestones with people, names that "
        "do not exist, and entries that are malformed. Exits 1 if there is any. Other commands "
        "refuse a plan with unknown names or malformed entries, and work on one with the other "
        "problems.",
    );
    return p;
}
