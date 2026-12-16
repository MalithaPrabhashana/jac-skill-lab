"""The command line: parsing it, running each command, and printing what it finds."""
import argparse;
import json;
import os;
import sys;

obj UsageError(Exception) {}

glob MUTATING: list[str] = [
    "add-person",
    "add-team",
    "join",
    "add-task",
    "add-approval",
    "add-milestone",
    "add-holiday",
    "assign",
    "wait",
    "done",
];

def build_parser -> any;
def run(argv: list[str]) -> int;
def dispatch(args: any, path: str);
def fail(message: str);
def describe(i: Item) -> str;
def status_of(i: Item) -> str;
def plural(n: int, word: str) -> str;
def table(rows: list[list[str]]) -> list[str];
def check_name(text: str, what: str) -> str;
def cmd_init(args: any, path: str);
def cmd_add_person(args: any);
def cmd_add_team(args: any);
def cmd_join(args: any);
def cmd_add_item(args: any);
def cmd_add_holiday(args: any);
def cmd_assign(args: any);
def cmd_wait(args: any);
def cmd_done(args: any);
def cmd_items;
def cmd_people;
def cmd_teams;
def cmd_show(args: any);
def cmd_person(args: any);
def cmd_team(args: any);
def wait_note(e: Waits) -> str;
def chain_rows(found: list[tuple[Item, int]]) -> list[str];
def cmd_blocked_by(args: any);
def cmd_impact(args: any);
def cmd_ready;
def cmd_unowned(args: any);
def parse_slip(text: str) -> tuple[str, int];
def schedule_lines(plan: Schedule) -> list[str];
def cmd_schedule(args: any);
def cmd_check(path: str, problems: list[str]);
