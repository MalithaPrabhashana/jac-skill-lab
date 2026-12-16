"""Where planboard starts: it reads the command line, runs the command on the plan file, and prints what it found."""

import argparse;
import os;
import sys;
import from datetime { date }

glob found_problems: bool = False;

glob READS: list[str] = [
    "list",
    "show",
    "blocked-by",
    "impact",
    "ready",
    "unowned",
    "schedule",
    "check",
];

def build_parser -> argparse.ArgumentParser;

def table(rows: list[list[str]]) -> list[str];

def days_text(n: int) -> str;

def status_of(it: Item) -> str;

def time_text(it: Item) -> str;

def who_text(it: Item) -> str;

def wait_text(w: Wait) -> str;

def steps_text(n: int) -> str;

def day_text(d: date) -> str;

def schedule_lines(s: Schedule) -> list[str];

def cmd_schedule(slip: str | None) -> list[str];

def show_reach(found: list[Reach], none_text: str, head: str, open_only: bool) -> list[str];

def cmd_init(path: str, called: str, start: str) -> list[str];

def cmd_add(what: str, called: str, days: int, approver: str) -> list[str];

def list_items -> list[str];

def list_people -> list[str];

def list_teams -> list[str];

def list_holidays -> list[str];

def show_item(it: Item) -> list[str];

def show_person(who: Person) -> list[str];

def show_team(t: Team) -> list[str];

def loop_note(it: Item) -> list[str];

def cmd_check(path: str, problems: list[str]) -> list[str];

def execute(ns: argparse.Namespace) -> list[str];

def run_command(ns: argparse.Namespace, command: str) -> list[str];

def main(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(main(sys.argv[1:]));
}
