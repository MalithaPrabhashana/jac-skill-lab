"""Where planboard starts: it reads the command line, runs one command on the plan file and prints the answer.

Exit status: 0 when the command worked, 1 when the plan or a name in it is wrong, 2 when the command line is wrong.
"""
import argparse;
import os;
import sys;
import from datetime { date }

def positive_int(text: str) -> int;

def count_int(text: str) -> int;

def date_arg(text: str) -> str;

def build_parser -> argparse.ArgumentParser;

def table(rows: list[list[str]], indent: str = "") -> list[str];

def say(lines: list[str]);

def days_text(n: int) -> str;

def status_text(it: Item, state: dict[str, bool]) -> str;

def who_text(it: Item) -> str;

def describe(it: Item, state: dict[str, bool]) -> str;

def wait_rows(edges: list[WaitsFor], forward: bool, state: dict[str, bool]) -> list[list[str]];

def cmd_init(args: any, path: str) -> int;

def cmd_add(args: any, path: str) -> int;

def cmd_join(args: any, path: str) -> int;

def cmd_done(args: any, path: str) -> int;

def cmd_items(args: any, path: str) -> int;

def cmd_people(args: any, path: str) -> int;

def cmd_teams(args: any, path: str) -> int;

def cmd_show(args: any, path: str) -> int;

def cmd_person(args: any, path: str) -> int;

def cmd_team(args: any, path: str) -> int;

def cmd_assign(args: any, path: str) -> int;

def cmd_wait(args: any, path: str) -> int;

def step_rows(found: list[Step], state: dict[str, bool]) -> list[list[str]];

def cmd_chain(args: any, path: str) -> int;

def cmd_ready(args: any, path: str) -> int;

def cmd_unowned(args: any, path: str) -> int;

def slip_arg(text: str) -> tuple[str, int];

def day_text(d: date | None) -> str;

def schedule_rows(plan: Schedule, base: Schedule | None) -> list[list[str]];

def cmd_schedule(args: any, path: str) -> int;

def cmd_check(args: any, path: str) -> int;

def dispatch(command: str, args: any, path: str) -> int;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
