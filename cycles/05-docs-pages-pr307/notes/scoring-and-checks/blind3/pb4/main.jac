"""Planboard's command line: parses a command, runs it against plan.json, and prints plain text."""
import argparse;
import os;
import sys;

glob USAGE_ERROR: int = 2;

obj UsageError(Exception) {}

obj PlanProblems(Exception) {}

def parser -> argparse.ArgumentParser;

def main(argv: list[str]) -> int;

def run(args: any, path: str) -> list[str];

def name_arg(called: str) -> str;

def init_plan(args: any, path: str) -> list[str];

def status(plan: Plan, it: Item) -> str;

def size(it: Item) -> str;

def who_line(plan: Plan, it: Item) -> str;

def item_line(plan: Plan, it: Item) -> str;

def step_line(plan: Plan, s: Step) -> str;

def wait_text(e: Waits) -> str;

def loop_note(it: Item) -> list[str];

def check_plan(plan: Plan) -> list[str];

def parse_if(text: str) -> tuple[str, int];

def schedule_lines(plan: Plan, what_if: str | None) -> list[str];

def show_item(plan: Plan, it: Item) -> list[str];

def show_person(plan: Plan, who: Person) -> list[str];

def show_team(plan: Plan, t: Team) -> list[str];

with entry:__main__ {
    sys.exit(main(sys.argv[1:]));
}
