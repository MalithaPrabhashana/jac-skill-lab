"""Where plotkeeper starts: the command line, each command's work, and the exit status it ends with."""

import argparse;
import sys;

glob ABOUT: str = "Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
    "and when, which plants grow well or badly together, and what needs water. The garden is kept "
    "in plotkeeper.json in the current folder.";

glob EPILOG: str = "Exit status: 0 when it worked, 1 for a wrong name (or a change the garden "
    "refuses), 2 for a wrong command line. `plotkeeper COMMAND --help` explains a command.";

def build_parser -> argparse.ArgumentParser;

def day_or_today(given: str) -> str;

def perform(args: any, path: str) -> str;

def run_cli(argv: list[str], path: str) -> int;

with entry:__main__ {
    sys.exit(run_cli(sys.argv[1:], GARDEN_FILE));
}
