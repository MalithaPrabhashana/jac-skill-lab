"""The command line: parses it, runs the command on the plan file, and gathers the reply."""

import argparse;
import io;
import os;
import sys;
import from typing { Callable }

obj Reply {
    has code: int = 0,
        out: list[str] = [],
        err: list[str] = [];
}

obj Usage(Exception) {}

glob ABOUT: str = """Planboard keeps a project plan in one JSON file (plan.json here, or the file
given with --file) and answers questions about it: what is holding an item up,
what slips if an item slips, and when the whole thing can finish.

A plan has work items of three kinds: a task (an estimate in working days, a
lead and helpers), an approval (always 1 working day, exactly one approver) and
a milestone (takes no time, nobody assigned, done when everything it waits for
is done). Items wait for other items, with an optional gap in working days.

Exit status: 0 when it worked, 1 when the plan or a name is wrong, 2 when the
command line is wrong. Run `planboard COMMAND --help` for each command.""";

glob EXAMPLES: str = """examples:
  planboard init Website --start 2027-01-04
  planboard add person ann
  planboard add task design --estimate 3
  planboard assign design ann
  planboard add task build --estimate 5
  planboard wait build design --gap 1 --reason "review the design"
  planboard schedule""";

def add_file_option(p: any);

def command(subs: any, called: str, summary: str, details: str = "") -> any;

def make_parser -> any;

def parse(argv: list[str], reply: Reply) -> any;

def name_arg(value: any, what: str) -> str;

def day_arg(value: any) -> str;

def read_for_change(path: str) -> Plan;

def read_for_look(path: str, reply: Reply) -> Plan;

def change(path: str, work: Callable[[Plan], list[str]]) -> list[str];

def run_init(args: any, path: str) -> list[str];

def run_add(args: any, path: str) -> list[str];

def run_holiday(args: any, path: str) -> list[str];

def run_list(args: any, path: str, reply: Reply) -> list[str];

def run_show(args: any, path: str, reply: Reply) -> list[str];

def dispatch(args: any, path: str, reply: Reply) -> list[str];

def run_cli(argv: list[str]) -> Reply;
