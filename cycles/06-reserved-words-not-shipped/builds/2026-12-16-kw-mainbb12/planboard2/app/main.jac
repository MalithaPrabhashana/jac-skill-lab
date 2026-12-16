"""Where planboard starts: reads the command line, loads the plan, runs the command and sets the exit status."""
import argparse;
import os;
import sys;
import from datetime { date }

glob changing: set[str] = {"add", "join", "done", "assign", "unassign", "wait"};

def iso_day(text: str) -> date;

def slip_arg(text: str) -> tuple[str, int];

def build_parser -> argparse.ArgumentParser;

def dispatch(args: any) -> list[str];

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
