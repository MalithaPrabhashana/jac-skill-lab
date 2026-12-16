"""The command line: reads the words given, runs one command on the plan file, and says what happened."""
import os;
import from datetime { date }

obj Spec {
    has name: str,
        args: list[str],
        usage: str,
        summary: str,
        details: str = "",
        options: dict[str, bool] = {},
        loads: bool = True,
        saves: bool = False;
}

obj Args {
    has command: str = "",
        pos: list[str] = [],
        opts: dict[str, str] = {},
        file: str = "plan.json",
        help: bool = False;
}

obj Outcome {
    has code: int = 0,
        out: list[str] = [],
        err: list[str] = [];
}

glob SPECS: list[Spec] = [
    Spec(
        name="init",
        args=["PROJECT"],
        usage="init PROJECT [--start YYYY-MM-DD] [--force]",
        summary="start an empty plan",
        details="Writes a new plan with the project's name and its start date (today when --start "
            "is not given).\n"
            "Refuses to replace a plan that is there already, unless --force is given.",
        options={"--start": True, "--force": False},
        loads=False,
        saves=True,
    ),
    Spec(
        name="add-person",
        args=["NAME"],
        usage="add-person NAME",
        summary="add a person",
        saves=True,
    ),
    Spec(name="add-team", args=["NAME"], usage="add-team NAME", summary="add a team", saves=True),
    Spec(
        name="join",
        args=["PERSON", "TEAM"],
        usage="join PERSON TEAM",
        summary="put a person in a team",
        details="A person can be in several teams.",
        saves=True,
    ),
    Spec(
        name="leave",
        args=["PERSON", "TEAM"],
        usage="leave PERSON TEAM",
        summary="take a person out of a team",
        saves=True,
    ),
    Spec(
        name="add-task",
        args=["NAME", "DAYS"],
        usage="add-task NAME DAYS",
        summary="add a task that takes DAYS working days",
        details="DAYS is the estimate, a whole number of working days, 1 or more.",
        saves=True,
    ),
    Spec(
        name="add-approval",
        args=["NAME", "APPROVER"],
        usage="add-approval NAME APPROVER",
        summary="add an approval, which takes 1 working day and has one approver",
        saves=True,
    ),
    Spec(
        name="add-milestone",
        args=["NAME"],
        usage="add-milestone NAME",
        summary="add a milestone, which takes no time and is done when all it waits for is done",
        saves=True,
    ),
    Spec(
        name="done",
        args=["ITEM"],
        usage="done ITEM",
        summary="mark a task or an approval as done",
        details="A milestone cannot be marked: it is done as soon as everything it waits for is "
            "done.",
        saves=True,
    ),
    Spec(
        name="reopen",
        args=["ITEM"],
        usage="reopen ITEM",
        summary="mark a done task or approval as open again",
        saves=True,
    ),
    Spec(
        name="holiday",
        args=["DATE"],
        usage="holiday YYYY-MM-DD",
        summary="add a holiday, a day nobody works",
        saves=True,
    ),
    Spec(
        name="assign",
        args=["ITEM", "PERSON"],
        usage="assign ITEM PERSON [--as lead|helper|approver]",
        summary="put a person on an item",
        details="A task has one lead at most (the default role) and any number of helpers.\n"
            "An approval has exactly one approver: assigning another replaces it.\n"
            "A milestone has nobody on it.",
        options={"--as": True},
        saves=True,
    ),
    Spec(
        name="unassign",
        args=["ITEM", "PERSON"],
        usage="unassign ITEM PERSON",
        summary="take a person off a task",
        saves=True,
    ),
    Spec(
        name="wait",
        args=["ITEM", "BEFORE"],
        usage="wait ITEM BEFORE [--gap DAYS] [--reason TEXT]",
        summary="say that ITEM waits for BEFORE",
        details="ITEM cannot start until BEFORE is done, and then not for --gap more working days "
            "(0 when not given).\n"
            "--reason says why, as in --reason \"needs 2 days to cure\".\n"
            "Saying it again replaces the gap and the reason.\n"
            "A wait that would make a loop is refused, and the loop is named.",
        options={"--gap": True, "--reason": True},
        saves=True,
    ),
    Spec(
        name="unwait",
        args=["ITEM", "BEFORE"],
        usage="unwait ITEM BEFORE",
        summary="say that ITEM no longer waits for BEFORE",
        saves=True,
    ),
    Spec(
        name="show",
        args=["ITEM"],
        usage="show ITEM",
        summary="show one item with everything known about it",
        details="Its kind, size and state, what it waits for directly and what waits for it "
            "directly (each with gap and reason), and who is on it.",
    ),
    Spec(
        name="person",
        args=["NAME"],
        usage="person NAME",
        summary="show a person: their teams, and their open items with their role on each",
    ),
    Spec(
        name="team",
        args=["NAME"],
        usage="team NAME",
        summary="show a team: its members, and how many open items each one leads",
    ),
    Spec(
        name="blocked-by",
        args=["ITEM"],
        usage="blocked-by ITEM",
        summary="list everything that has to finish before ITEM can start",
        details="Follows the waits however far back, nearest first, each with how many steps away "
            "it is.\n"
            "An item reached by several paths is listed once, at its nearest.",
    ),
    Spec(
        name="impact",
        args=["ITEM"],
        usage="impact ITEM",
        summary="list everything that moves if ITEM slips",
        details="Follows what waits for ITEM however far forward, nearest first, each with how "
            "many steps away it is.\n"
            "An item reached by several paths is listed once, at its nearest.",
    ),
    Spec(
        name="ready",
        args=[],
        usage="ready",
        summary="list the open items that could start today",
        details="An open task or approval is ready when everything it waits for is done.",
    ),
    Spec(
        name="unowned",
        args=["ITEM"],
        usage="unowned ITEM",
        summary="find the nearest open item ITEM waits on that has no lead",
        details="Looks back along the waits, nearest first, and stops at the first open task with "
            "no lead\n"
            "(or open approval with no approver). Milestones never have anyone, and are passed "
            "over.",
    ),
    Spec(
        name="schedule",
        args=[],
        usage="schedule [--if ITEM+DAYS]",
        summary="show the earliest start and finish of every open item, and when the project "
            "finishes",
        details="Counts working days, Monday to Friday less the plan's holidays, from the "
            "project's start date,\n"
            "with each item's estimate and each wait's gap. Items marked * are on the longest "
            "chain: they have no room to slip.\n"
            "With --if ITEM+DAYS, shows the schedule as if ITEM took DAYS more working days, and "
            "how far the finish moves.",
        options={"--if": True},
    ),
    Spec(
        name="check",
        args=[],
        usage="check",
        summary="read a plan file edited by hand and report every problem in it",
        details="Reports loops (each one named), approvals with no approver or with an estimate, "
            "milestones with people,\n"
            "names that do not exist, and anything else the file says that a plan cannot. Exit "
            "status 1 when there is a problem.",
        loads=False,
    ),
    Spec(name="items", args=[], usage="items", summary="list the work items, one a line"),
    Spec(name="people", args=[], usage="people", summary="list the people, one a line"),
    Spec(name="teams", args=[], usage="teams", summary="list the teams, one a line"),
    Spec(
        name="holidays",
        args=[],
        usage="holidays",
        summary="list the project's start date and its holidays",
    ),
];

glob TOOL_HELP: str = "planboard keeps a project plan and answers questions about it.\n\n"
    "Usage: planboard [--file PLAN] COMMAND [ARGUMENTS]\n\n"
    "The plan is plan.json in the current folder, or the file given with --file.\n"
    "'planboard COMMAND --help' explains a command.\n"
    "Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the command line is "
    "wrong.";

def spec_for(called: str) -> Spec | None;
def tool_help -> list[str];
def command_help(s: Spec) -> list[str];
def parse_args(argv: list[str]) -> Args;
def execute(argv: list[str]) -> Outcome;
def start_plan(a: Args) -> Board;
def dispatch(a: Args, b: Board, notes: list[str]) -> list[str];
def cmd_items(b: Board) -> list[str];
def cmd_people(b: Board) -> list[str];
def cmd_teams(b: Board) -> list[str];
def status_of(b: Board, it: Item) -> str;
def item_line(b: Board, it: Item) -> str;
def mark_done(b: Board, called: str, done: bool) -> list[str];
def wait_line(e: WaitsFor, other: Item) -> str;
def cmd_show(b: Board, it: Item) -> list[str];
def cmd_check(path: str) -> Outcome;
def refuse_loop(it: Item, before: Item);
def loop_note(it: Item) -> list[str];
def cmd_schedule(b: Board, what_if: str) -> list[str];
def schedule_lines(sched: Schedule) -> list[str];
def reached_lines(b: Board, found: list[Reached], none_text: str) -> list[str];
def cmd_person(b: Board, who: Person) -> list[str];
def cmd_team(b: Board, team: Team) -> list[str];
