"""The planboard command line: its parser, its help, and one handler per command that prints plain text.

A handler returns the exit status: 0 when the command worked, 1 when the plan or a name is wrong.
A wrong command line exits 2, from the parser or from a UsageError.
"""
import argparse;
import os;
import sys;

obj UsageError(Exception) {}

def build_parser -> any;
def command(subs: any, shared: any, name: str, summary: str, detail: str) -> any;
def run(argv: list[str]) -> int;
def dispatch(chosen: str, args: any, path: str) -> int;
def open_plan(path: str, writing: bool) -> Loaded;
def columns(rows: list[list[str]]) -> list[str];
def days_text(n: int) -> str;
def names_text(names: list[str]) -> str;
def status_text(item: Item) -> str;
def who_text(item: Item) -> str;
def wait_text(name: str, link: WaitsFor) -> str;
def cmd_init(args: any, path: str) -> int;
def cmd_add_person(args: any, path: str) -> int;
def cmd_add_team(args: any, path: str) -> int;
def cmd_join(args: any, path: str) -> int;
def cmd_leave(args: any, path: str) -> int;
def cmd_add_item(args: any, path: str, kind: str) -> int;
def cmd_add_holiday(args: any, path: str) -> int;
def cmd_done(args: any, path: str, done: bool) -> int;
def cmd_list(args: any, path: str) -> int;
def cmd_show(args: any, path: str) -> int;
def cmd_assign(args: any, path: str) -> int;
def cmd_unassign(args: any, path: str) -> int;
def cmd_wait(args: any, path: str) -> int;
def cmd_unwait(args: any, path: str) -> int;
def cmd_person(args: any, path: str) -> int;
def cmd_team(args: any, path: str) -> int;
def print_reached(found: list[Reached], none_text: str);
def cmd_blocked_by(args: any, path: str) -> int;
def cmd_impact(args: any, path: str) -> int;
def cmd_ready(args: any, path: str) -> int;
def cmd_unowned(args: any, path: str) -> int;
def parse_what_if(text: str) -> tuple[str, int];
def print_timeline(plan: Timeline);
def cmd_schedule(args: any, path: str) -> int;
def cmd_check(args: any, path: str) -> int;
