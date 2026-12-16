"""Where plotkeeper starts: it reads the command line, runs the command on the garden kept here, and exits."""
import argparse;
import sys;
import from datetime { date }

glob GARDEN_FILE: str = "plotkeeper.json";

glob EXIT_OK: int = 0;

glob EXIT_NAME: int = 1;

glob EXIT_USAGE: int = 2;

glob EXIT_REFUSED: int = 3;

def parser -> any;

def run(argv: list[str]) -> int;

def day_or(given: any, today: str) -> str;

def dispatch(args: any, today: str) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
