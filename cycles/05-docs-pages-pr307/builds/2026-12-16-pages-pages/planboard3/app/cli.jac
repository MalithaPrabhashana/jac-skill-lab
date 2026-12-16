"""The command line: parsing a planboard command, carrying it out on the plan, and the lines it prints."""

import argparse;
import os;

obj Outcome {
    has code: int = 0,
        lines: list[str] = [],
        error: str = "";
}

glob ABOUT: str = "Planboard keeps a project plan in a JSON file and answers questions about it: "
    "what holds an item up, what slips if it slips, and when the project can finish.";

def make_parser -> any;

def run(argv: list[str]) -> Outcome;

def dispatch(args: any, out: Outcome);

def checked_name(called: str) -> str;

def checked_date(text: str) -> str;

def do_init(path: str, called: str, start: str, force: bool, out: Outcome);

def day_text(text: str) -> str;

def do_add(args: any, out: Outcome);

def do_join(who_name: str, team_name: str, out: Outcome);

def do_leave(who_name: str, team_name: str, out: Outcome);

def do_holiday(text: str, label: str, out: Outcome);

def do_done(called: str, finished: bool, out: Outcome);

def item_line(it: Item) -> str;

def do_list(what: str, only_open: bool, out: Outcome);

def do_show(called: str, out: Outcome);

def wait_line(other: Item, gap: int, reason: str) -> str;

def show_item(it: Item, out: Outcome);

def show_person(who: Person, out: Outcome);

def open_work(who: Person) -> list[tuple[Item, str]];

def show_team(tm: Team, out: Outcome);

def do_assign(called: str, who_name: str, role: str, out: Outcome);

def do_unassign(called: str, who_name: str, out: Outcome);

def do_wait(called: str, other_name: str, gap: int, reason: str, out: Outcome);

def do_unwait(called: str, other_name: str, out: Outcome);

def do_check(path: str, out: Outcome);

def step_line(s: Step) -> str;

def loop_note(it: Item, out: Outcome);

def do_blocked_by(called: str, out: Outcome);

def do_impact(called: str, out: Outcome);

def do_ready(out: Outcome);

def do_unowned(called: str, out: Outcome);

def columns(rows: list[list[str]]) -> list[str];

def plural(n: int, word: str) -> str;

def timeline_lines(tl: Timeline, out: Outcome);

def do_schedule(what_if: str | None, out: Outcome);
