"""The command line: parsing planboard's arguments, running a command, and the text it prints."""
import os;

glob notes: list[str] = [];

obj UsageError(Exception) {}

obj Outcome {
    has status: int = 0,
        out: list[str] = [],
        err: list[str] = [];
}

obj Command {
    has name: str,
        usage: str,
        summary: str,
        details: str,
        valued: list[str] = [],
        flags: list[str] = [],
        min_pos: int = 0,
        max_pos: int = 0;
}

obj Args {
    has pos: list[str] = [],
        opts: dict[str, str] = {},
        flags: list[str] = [];
}

def commands -> list[Command];
def find_command(called: str) -> Command | None;
def main_help -> list[str];
def command_help(c: Command) -> list[str];
def parse_args(c: Command, args: list[str]) -> Args;
def to_count(text: str, what: str) -> int;
def table(rows: list[list[str]]) -> list[str];
def status_word(it: Item) -> str;
def item_line(it: Item) -> list[str];
def wait_text(other: Item, w: Wait) -> str;
def run(argv: list[str]) -> Outcome;
def dispatch(c: Command, a: Args, path: str, out: list[str]);
def open_plan(path: str, changing: bool = False) -> Plan;
def cmd_check(a: Args, path: str, out: list[str]);
def cmd_init(a: Args, path: str, out: list[str]);
def cmd_add(a: Args, path: str, out: list[str]);
def cmd_join(a: Args, path: str, out: list[str], joining: bool);
def cmd_done(a: Args, path: str, out: list[str], finishing: bool);
def cmd_list(a: Args, path: str, out: list[str]);
def cmd_show(a: Args, path: str, out: list[str]);
def cmd_person(a: Args, path: str, out: list[str]);
def cmd_team(a: Args, path: str, out: list[str]);
def cmd_assign(a: Args, path: str, out: list[str]);
def cmd_unassign(a: Args, path: str, out: list[str]);
def cmd_holiday(a: Args, path: str, out: list[str]);
def cmd_wait(a: Args, path: str, out: list[str]);
def cmd_unwait(a: Args, path: str, out: list[str]);
def cmd_reach(a: Args, path: str, out: list[str], upstream: bool);
def cmd_ready(a: Args, path: str, out: list[str]);
def cmd_unowned(a: Args, path: str, out: list[str]);
def schedule_lines(plan: Plan, sched: Schedule) -> list[str];
def cmd_schedule(a: Args, path: str, out: list[str]);
