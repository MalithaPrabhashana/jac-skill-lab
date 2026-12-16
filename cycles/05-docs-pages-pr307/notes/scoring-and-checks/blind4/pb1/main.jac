"""Where planboard starts: it reads the command line, runs one command on the plan file and prints what it found."""
import argparse;
import os;
import sys;
import from datetime { date }

obj UsageError(Exception) {}

obj CheckFailed(Exception) {}

def make_parser -> argparse.ArgumentParser;
def plan_path(args: any) -> str;
def status_of(it: Item) -> str;
def item_line(it: Item, width: int) -> str;
def cmd_init(args: any) -> list[str];
def cmd_add_person(args: any) -> list[str];
def cmd_add_team(args: any) -> list[str];
def cmd_join(args: any) -> list[str];
def cmd_add_task(args: any) -> list[str];
def cmd_add_approval(args: any) -> list[str];
def cmd_add_milestone(args: any) -> list[str];
def cmd_done(args: any) -> list[str];
def cmd_holiday(args: any) -> list[str];
def cmd_items(args: any) -> list[str];
def cmd_people(args: any) -> list[str];
def cmd_teams(args: any) -> list[str];
def cmd_show(args: any) -> list[str];
def link_line(it: Item, e: WaitsFor, width: int) -> str;
def cmd_assign(args: any) -> list[str];
def cmd_wait(args: any) -> list[str];
def cmd_person(args: any) -> list[str];
def cmd_team(args: any) -> list[str];
def reach_lines(found: list[Reach]) -> list[str];
def cmd_blocked_by(args: any) -> list[str];
def cmd_impact(args: any) -> list[str];
def cmd_ready(args: any) -> list[str];
def cmd_unowned(args: any) -> list[str];
def parse_what_if(text: str) -> tuple[str, int];
def day_text(d: date) -> str;
def schedule_lines(plan: Plan, sch: Schedule) -> list[str];
def cmd_schedule(args: any) -> list[str];
def open_plan(path: str, changing: bool) -> Plan;
def cmd_check(args: any) -> list[str];
def run_command(args: any) -> list[str];
def main(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(main(sys.argv[1:]));
}
