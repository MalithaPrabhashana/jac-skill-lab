"""Where plotkeeper starts: its command line, which reads and changes the garden kept in the current folder."""
import argparse;
import sys;
import from datetime { date }

glob OK: int = 0;

glob WRONG_NAME: int = 1;

glob WRONG_COMMAND_LINE: int = 2;

def iso_date(text: str) -> date;

def positive(text: str) -> int;

def make_parser -> argparse.ArgumentParser;

def say(text: str);

def complain(text: str);

def run(argv: list[str], folder: str = "") -> int;

def pick_day(given: any) -> date;

def dispatch(command: str, args: any, path: str) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
