"""The command line: parses the arguments, runs one command on the plan file and says what it printed and its status."""
import argparse;
import os;
import from datetime { date }

obj UsageError(Exception) {}

obj Outcome {
    has status: int = 0,
        out: list[str] = [],
        err: list[str] = [],
        path: str = "plan.json";
}

glob DESCRIPTION: str = "Planboard keeps a project plan in a JSON file and answers questions about "
    "it: what holds an item up, what slips when it slips, and when the project can finish.";

glob EPILOG: str = "Exit status: 0 when the command worked, 1 when the plan or a name in it is "
    "wrong, 2 when the command line is wrong. `planboard COMMAND --help` explains a command.";

def make_parser -> argparse.ArgumentParser;

def run_command(argv: list[str]) -> Outcome;

def open_plan(o: Outcome, writing: bool) -> Loaded;

def table(rows: list[list[str]]) -> list[str];

def days(n: int) -> str;

def item_row(i: Item) -> list[str];

def cmd_init(ns: any, o: Outcome);

def cmd_add_person(ns: any, o: Outcome);

def cmd_add_team(ns: any, o: Outcome);

def cmd_join(ns: any, o: Outcome);

def cmd_add_task(ns: any, o: Outcome);

def cmd_add_approval(ns: any, o: Outcome);

def cmd_add_milestone(ns: any, o: Outcome);

def cmd_holiday(ns: any, o: Outcome);

def cmd_done(ns: any, o: Outcome);

def cmd_reopen(ns: any, o: Outcome);

def cmd_items(ns: any, o: Outcome);

def cmd_people(ns: any, o: Outcome);

def cmd_teams(ns: any, o: Outcome);

def cmd_holidays(ns: any, o: Outcome);

def cmd_show(ns: any, o: Outcome);

def cmd_person(ns: any, o: Outcome);

def cmd_team(ns: any, o: Outcome);

def cmd_assign(ns: any, o: Outcome);

def cmd_unassign(ns: any, o: Outcome);

def cmd_wait(ns: any, o: Outcome);

def cmd_unwait(ns: any, o: Outcome);

def link_rows(found: list[Link]) -> list[str];

def cmd_blocked_by(ns: any, o: Outcome);

def cmd_impact(ns: any, o: Outcome);

def cmd_ready(ns: any, o: Outcome);

def cmd_unowned(ns: any, o: Outcome);

def day_text(d: date) -> str;

def parse_slip(text: str) -> tuple[str, int];

def schedule_lines(project: Project, cal: Calendar, plan: Schedule) -> list[str];

def cmd_schedule(ns: any, o: Outcome);

def cmd_check(ns: any, o: Outcome);
