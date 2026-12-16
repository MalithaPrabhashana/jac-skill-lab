"""Where planboard starts: it reads the command line, runs one command on the plan file, and prints what it found.

Every command writes its lines to an `Out` rather than to the terminal, so the tests run commands
end to end and read what they printed. `run` returns the exit status: 0 when the command worked,
1 when the plan or a name in it is wrong, 2 when the command line is wrong."""
import os;
import sys;
import textwrap;
import from datetime { date }

obj Out {
    has lines: list[str] = [],
        errors: list[str] = [];

    def say(text: str);
    def warn(text: str);
}

obj Command {
    has section: str,
        name: str,
        args: str,
        summary: str,
        details: str = "",
        positionals: int = 0,
        options: list[str] = [],
        flags: list[str] = [];
}

obj Args {
    has words: list[str] = [],
        opts: dict[str, str] = {},
        flags: list[str] = [];

    def option(called: str) -> str | None;
    def has_flag(called: str) -> bool;
}

def commands -> list[Command];

def find_command(called: str) -> Command | None;

def overview -> list[str];

def help_of(cmd: Command) -> list[str];

def split_file(argv: list[str]) -> tuple[str, list[str]];

def parse_args(cmd: Command, words: list[str]) -> Args;

def whole(text: str, what: str, least: int) -> int;

def day_of(text: str, what: str) -> date;

def table(rows: list[list[str]]) -> list[str];

def days(n: int) -> str;

def plural(n: int, one: str, many: str) -> str;

def status(it: Item) -> str;

def open_plan(path: str, writing: bool, out: Out) -> Plan;

def run(argv: list[str], out: Out) -> int;

def dispatch(cmd: Command, a: Args, path: str, out: Out);

def do_init(a: Args, path: str, out: Out);

def do_add_task(a: Args, path: str, out: Out);

def do_add_approval(a: Args, path: str, out: Out);

def do_add_milestone(a: Args, path: str, out: Out);

def do_add_person(a: Args, path: str, out: Out);

def do_add_team(a: Args, path: str, out: Out);

def do_add_holiday(a: Args, path: str, out: Out);

def do_join(a: Args, path: str, out: Out);

def do_done(a: Args, path: str, out: Out);

def do_assign(a: Args, path: str, out: Out);

def do_unassign(a: Args, path: str, out: Out);

def do_wait(a: Args, path: str, out: Out);

def do_unwait(a: Args, path: str, out: Out);

def do_items(a: Args, path: str, out: Out);

def do_people(a: Args, path: str, out: Out);

def do_teams(a: Args, path: str, out: Out);

def do_holidays(a: Args, path: str, out: Out);

def do_show(a: Args, path: str, out: Out);

def do_person(a: Args, path: str, out: Out);

def do_team(a: Args, path: str, out: Out);

def plan_problems(plan: Plan) -> list[str];

def hop_rows(hops: list[Hop]) -> list[list[str]];

def do_blocked_by(a: Args, path: str, out: Out);

def do_impact(a: Args, path: str, out: Out);

def do_ready(a: Args, path: str, out: Out);

def do_unowned(a: Args, path: str, out: Out);

def when(d: date) -> str;

def slip_of(text: str) -> tuple[str, int];

def timeline_lines(line: Timeline) -> list[str];

def do_schedule(a: Args, path: str, out: Out);

def do_check(a: Args, path: str, out: Out);

with entry:__main__ {
    out = Out();
    code = run(sys.argv[1:], out);
    for line in out.lines {
        print(line);
    }
    for line in out.errors {
        print(line, file=sys.stderr);
    }
    sys.exit(code);
}
