"""Where plotkeeper starts: the command line, which reads and changes the garden or starts a chat."""

import argparse;
import sys;

glob EXIT_OK: int = 0,
     EXIT_NAME: int = 1,
     EXIT_USAGE: int = 2;

def day_arg(text: str) -> str;

def count_arg(text: str) -> int;

def build_parser -> argparse.ArgumentParser;

def say(lines: list[str], empty: str);

def dispatch(args: argparse.Namespace) -> bool;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
