"""Where planboard starts: it reads the command line, runs the command on the plan file and sets the exit status."""

import argparse;
import sys;

glob CHANGES: set[str] = {
    "add-person",
    "add-team",
    "join",
    "add-task",
    "add-approval",
    "add-milestone",
    "done",
    "holiday",
    "assign",
    "wait",
};

def make_parser -> argparse.ArgumentParser;
def dispatch(command: str, args: any) -> list[str];
def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
