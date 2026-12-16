"""Where plotkeeper starts: the command line, each command's work on the garden, and its exit status."""

import argparse;
import sys;
import from datetime { date }

def day(text: str) -> date;

def positive(text: str) -> int;

def parser -> argparse.ArgumentParser;

def today_or(given: date | None) -> date;

def run(argv: list[str]) -> int;

def perform(cmd: str, args: argparse.Namespace) -> str;

def change(cmd: str, args: argparse.Namespace) -> str;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
