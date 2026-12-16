"""Where planboard starts: it reads the command line, runs one command on the plan file and prints the answer.

Exit status: 0 when the command worked, 1 when the plan or a name in it is wrong, 2 when the command line is wrong.
"""
import argparse;
import os;
import sys;

obj UsageError(Exception) {}

def parser -> any;
def run(argv: list[str]) -> int;
def perform(args: any) -> int;
def say(lines: list[str]);
def open_plan(path: str) -> Project;
def cmd_init(path: str, args: any) -> int;
def cmd_add(path: str, kind: str, args: any) -> int;
def cmd_done(path: str, args: any) -> int;
def cmd_schedule(what_if: str | None) -> int;
def cmd_check(path: str) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
