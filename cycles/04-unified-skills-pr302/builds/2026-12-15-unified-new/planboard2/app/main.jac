"""Where planboard starts: it reads the command line, runs one command on the plan file and prints the answer."""
import os;
import sys;
import from datetime { date }

obj Findings(Exception) {
    has lines: list[str] = [];
}

obj Outcome {
    has code: int = 0,
        out: list[str] = [],
        err: list[str] = [];
}

def table(rows: list[list[str]]) -> list[str];

def days_text(n: int) -> str;

def steps_text(n: int) -> str;

def state_of(it: Item) -> str;

def item_size(it: Item) -> str;

def names(people: list[Person]) -> str;

def wait_rows(waits: list[Waits], forward: bool) -> list[str];

def link_lines(links: list[Link], empty: str) -> list[str];

def cmd_init(args: any) -> list[str];

def cmd_add_person(args: any) -> list[str];

def cmd_add_team(args: any) -> list[str];

def cmd_join(args: any) -> list[str];

def cmd_leave(args: any) -> list[str];

def cmd_add_task(args: any) -> list[str];

def cmd_add_approval(args: any) -> list[str];

def cmd_add_milestone(args: any) -> list[str];

def cmd_add_holiday(args: any) -> list[str];

def cmd_done(args: any) -> list[str];

def cmd_list(args: any) -> list[str];

def cmd_assign(args: any) -> list[str];

def cmd_unassign(args: any) -> list[str];

def cmd_wait(args: any) -> list[str];

def cmd_unwait(args: any) -> list[str];

def cmd_show(args: any) -> list[str];

def cmd_show_person(args: any) -> list[str];

def cmd_show_team(args: any) -> list[str];

def cmd_blocked_by(args: any) -> list[str];

def cmd_impact(args: any) -> list[str];

def cmd_ready(args: any) -> list[str];

def cmd_unowned(args: any) -> list[str];

def day_text(d: date) -> str;

def timeline_lines(line: Timeline, slipped: str) -> list[str];

def cmd_schedule(args: any) -> list[str];

def cmd_check(args: any) -> list[str];

def open_plan(path: str);

glob handlers: dict[str, Callable[[any], list[str]]] = {
    "init": cmd_init,
    "add-person": cmd_add_person,
    "add-team": cmd_add_team,
    "join": cmd_join,
    "leave": cmd_leave,
    "add-task": cmd_add_task,
    "add-approval": cmd_add_approval,
    "add-milestone": cmd_add_milestone,
    "add-holiday": cmd_add_holiday,
    "done": cmd_done,
    "list": cmd_list,
    "assign": cmd_assign,
    "unassign": cmd_unassign,
    "wait": cmd_wait,
    "unwait": cmd_unwait,
    "show": cmd_show,
    "show-person": cmd_show_person,
    "show-team": cmd_show_team,
    "blocked-by": cmd_blocked_by,
    "impact": cmd_impact,
    "ready": cmd_ready,
    "unowned": cmd_unowned,
    "schedule": cmd_schedule,
    "check": cmd_check,
};

glob changing: set[str] = {
    "add-person",
    "add-team",
    "join",
    "leave",
    "add-task",
    "add-approval",
    "add-milestone",
    "add-holiday",
    "done",
    "assign",
    "unassign",
    "wait",
    "unwait",
};

def execute(argv: list[str]) -> Outcome;

with entry:__main__ {
    result = execute(sys.argv[1:]);
    for line in result.out {
        print(line);
    }
    for line in result.err {
        print(line, file=sys.stderr);
    }
    sys.exit(result.code);
}
