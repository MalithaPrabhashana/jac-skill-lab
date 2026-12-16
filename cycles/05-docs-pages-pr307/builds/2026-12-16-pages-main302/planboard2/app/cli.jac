"""The command line: parsing planboard's commands, running each against the plan file, and the text each prints."""
import argparse;
import os;

obj Outcome {
    has code: int = 0,
        out: list[str] = [],
        err: list[str] = [];
}

obj UsageError(Exception) {}

glob CHANGES: list[str] = [
    "add-person",
    "add-team",
    "join",
    "add-task",
    "add-approval",
    "add-milestone",
    "holiday",
    "done",
    "assign",
    "unassign",
    "wait",
    "unwait",
];

def whole_days(text: str) -> int;

def command(sub: any, called: str, summary: str, detail: str) -> any;

def build_parser -> argparse.ArgumentParser;

def execute(argv: list[str]) -> Outcome;

def run_command(called: str, args: any, path: str, result: Outcome);

def answer(called: str, args: any) -> list[str];

def cmd_init(args: any, path: str) -> list[str];

def cmd_join(who: str, team: str) -> list[str];

def cmd_done(it: Item) -> list[str];

def cmd_assign(it: Item, p: Person, role: str) -> list[str];

def cmd_unassign(it: Item, p: Person) -> list[str];

def cmd_wait(it: Item, on: Item, gap: int, reason: str) -> list[str];

def cmd_unwait(it: Item, on: Item) -> list[str];

def wait_terms(gap: int, reason: str) -> str;

def days(n: int) -> str;

def weekday_date(text: str) -> str;

def state_of(it: Item) -> str;

def describe(it: Item) -> str;

def table(rows: list[list[str]]) -> list[str];

def people_on(it: Item) -> str;

def list_items -> list[str];

def list_people -> list[str];

def list_teams -> list[str];

def wait_rows(pairs: list[tuple[Item, Item]], shown: list[Item]) -> list[str];

def show_item(it: Item) -> list[str];

def role_on(p: Person, it: Item) -> str;

def show_person(p: Person) -> list[str];

def show_team(t: Team) -> list[str];

def step_rows(reached: list[Step]) -> list[str];

def show_blocked_by(it: Item) -> list[str];

def show_impact(it: Item) -> list[str];

def show_ready -> list[str];

def show_unowned(it: Item) -> list[str];

def parse_what_if(text: str) -> tuple[str, int];

def schedule_lines(sched: Schedule) -> list[str];

def show_schedule(what_if: str | None) -> list[str];

def check_lines(path: str, found: list[str]) -> list[str];
