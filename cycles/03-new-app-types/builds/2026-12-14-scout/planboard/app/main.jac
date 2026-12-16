"""Where planboard starts: it reads the command line, runs one command on the plan file and prints the answer."""
import os;
import sys;
import from datetime { date }

obj Command {
    has name: str,
        usage: str,
        summary: str,
        details: str = "",
        values: list[str] = [],
        flags: list[str] = [],
        min_args: int = 0,
        max_args: int = 0,
        changes: bool = False;
}

obj Invocation {
    has file: str = "plan.json",
        command: str = "",
        args: list[str] = [],
        opts: dict[str, str] = {},
        flags: list[str] = [],
        wants_help: bool = False;
}

glob COMMANDS: dict[str, Command] = {};

glob TRYING: str = "";

def define(cmd: Command);

def setup_commands;

def run(argv: list[str]) -> int;

def parse_args(argv: list[str]) -> Invocation;

def dispatch(inv: Invocation) -> int;

def help_text -> str;

def command_help(cmd: Command) -> str;

def whole(text: str, what: str) -> int;

def plural(n: int, word: str) -> str;

def days_text(n: int) -> str;

def table(rows: list[list[str]]) -> list[str];

def say(line: str);

def warn(line: str);

def open_plan(inv: Invocation) -> Plan;

def open_plan_to_change(inv: Invocation) -> Plan;

def cmd_init(inv: Invocation) -> int;

def cmd_add(inv: Invocation) -> int;

def cmd_join(inv: Invocation) -> int;

def cmd_holiday(inv: Invocation) -> int;

def cmd_estimate(inv: Invocation) -> int;

def cmd_done(inv: Invocation) -> int;

def cmd_assign(inv: Invocation) -> int;

def cmd_unassign(inv: Invocation) -> int;

def cmd_wait(inv: Invocation) -> int;

def cmd_unwait(inv: Invocation) -> int;

def cmd_list(inv: Invocation) -> int;

def cmd_show(inv: Invocation) -> int;

def item_line(plan: Plan, it: Item, done: dict[str, bool]) -> list[str];

def show_item(plan: Plan, it: Item) -> int;

def wait_row(link: WaitsFor, other: Item, done: dict[str, bool]) -> list[str];

def role_of(plan: Plan, it: Item, who: Person) -> str;

def show_person(plan: Plan, who: Person) -> int;

def show_team(plan: Plan, group: Team) -> int;

def state_of(done: dict[str, bool], it: Item) -> str;

def cmd_chain(inv: Invocation) -> int;

def owner_text(plan: Plan, it: Item) -> str;

def cmd_ready(inv: Invocation) -> int;

def cmd_unowned(inv: Invocation) -> int;

def day_text(day: date) -> str;

def cmd_schedule(inv: Invocation) -> int;

def cmd_check(inv: Invocation) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
