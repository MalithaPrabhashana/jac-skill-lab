"""Where planboard starts: the command line, which reads the plan, answers or changes it, and writes it back."""

import argparse;
import os;
import sys;
import from datetime { date }

obj Outcome {
    has status: int = 0,
        lines: list[str] = [],
        errors: list[str] = [];
}

def build_parser -> argparse.ArgumentParser;

def run(argv: list[str]) -> Outcome;

def perform(args: any, out: Outcome);

def table(rows: list[list[str]], indent: str = "") -> list[str];

def days(n: int) -> str;

def names(people: list[Person]) -> str;

def who_line(it: Item) -> str;

def status_of(it: Item) -> str;

def length_of(it: Item) -> str;

def wait_line(name: str, w: WaitsFor) -> str;

def cmd_init(args: any, out: Outcome);

def cmd_add(args: any, out: Outcome);

def cmd_list(args: any, out: Outcome);

def cmd_show(args: any, out: Outcome);

def cmd_link(command: str, args: any, out: Outcome);

def steps_text(n: int) -> str;

def loop_note(it: Item, out: Outcome);

def cmd_chain(command: str, args: any, out: Outcome);

def parse_shift(text: str) -> tuple[str, int];

def when(d: date) -> str;

def schedule_rows(sched: Schedule) -> list[str];

def cmd_schedule(args: any, out: Outcome);

def cmd_check(args: any, out: Outcome);

def show_item(it: Item, out: Outcome);

def show_person(p: Person, out: Outcome);

def show_team(t: Team, out: Outcome);

with entry:__main__ {
    result = run(sys.argv[1:]);
    for line in result.lines {
        print(line);
    }
    for line in result.errors {
        print(line, file=sys.stderr);
    }
    sys.exit(result.status);
}
