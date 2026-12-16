"""Where planboard starts: the command line, each command's run, and the exit status (0 worked, 1 bad plan, 2 bad usage).

`run` takes the arguments and gives the status and the lines to print, raising PlanError for a wrong plan or name;
argparse itself ends a wrong command line with status 2.
"""

import argparse;
import os;
import sys;

def date_arg(text: str) -> str;
def parser -> any;
def audit(path: str) -> list[str];
def run(argv: list[str]) -> tuple[int, list[str]];
def main(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(main(sys.argv[1:]));
}
