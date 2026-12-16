"""Where planboard starts: the command line, each command's work, and the text it prints."""

import argparse;
import os;
import sys;
import from datetime { date }

glob out: list[str] = [];

glob errors: list[str] = [];

def emit(line: str);

def plural(n: int, word: str) -> str;

def valid_date(text: str) -> str;

def cmd_init(path: str, name: str, start: str);

def cmd_add_person(path: str, name: str);

def cmd_add_team(path: str, name: str);

def cmd_join(path: str, who: str, team: str);

def check_new_item(name: str);

def cmd_add_task(path: str, name: str, estimate: int);

def cmd_add_approval(path: str, name: str, approver: str);

def cmd_add_milestone(path: str, name: str);

def cmd_done(path: str, name: str);

def status_of(it: Item) -> str;

def item_line(it: Item) -> str;

def cmd_list(path: str, what: str);

def wait_text(e: WaitsFor, other: Item) -> str;

def cmd_show(path: str, name: str);

def cmd_person(path: str, name: str);

def open_leads(p: Person) -> int;

def cmd_team(path: str, name: str);

def cmd_holiday(path: str, day: str);

def cmd_assign(path: str, who: str, name: str, role: str);

def cmd_unassign(path: str, who: str, name: str);

def cmd_wait(path: str, name: str, on: str, gap: int, reason: str);

def reached_line(r: Reached) -> str;

def cmd_blocked_by(path: str, name: str);

def cmd_impact(path: str, name: str);

def cmd_ready(path: str);

def cmd_unowned(path: str, name: str);

def parse_slip(text: str) -> tuple[str, int];

def day_text(d: date) -> str;

def schedule_lines(sched: Schedule);

def cmd_schedule(path: str, slip: str | None);

def plan_problems -> list[str];

def cmd_check(path: str);

def days_arg(text: str) -> int;

def add_command(
    subs: any, name: str, summary: str, details: str, usage_example: str
) -> argparse.ArgumentParser;

def build_parser -> argparse.ArgumentParser;

def dispatch(args: any);

def execute(argv: list[str]) -> int;

with entry:__main__ {
    status = execute(sys.argv[1:]);
    for line in out {
        print(line);
    }
    for line in errors {
        print(line, file=sys.stderr);
    }
    sys.exit(status);
}
