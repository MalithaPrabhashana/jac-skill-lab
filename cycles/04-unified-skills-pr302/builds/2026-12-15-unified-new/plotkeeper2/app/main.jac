"""Where plotkeeper starts: the command line, each command a read or change of the garden kept in the current folder."""
import argparse;
import sys;

glob ABOUT: str = "Plotkeeper keeps track of a vegetable garden: its beds, what is planted where "
    "and when, which plants help or harm each other, and when each planting needs water. The "
    "garden is kept in plotkeeper.json in the current folder.";

glob STATUSES: str = "exit status: 0 when it worked, 1 for a wrong name (or a change the garden "
    "refuses), 2 for a wrong command line";

def build_parser -> argparse.ArgumentParser;

def positive(text: str) -> int;

def day_arg(text: str) -> str;

def fail(message: str) -> int;

def dispatch(args: any) -> bool;

def run(argv: list[str], path: str) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:], GARDEN_FILE));
}
