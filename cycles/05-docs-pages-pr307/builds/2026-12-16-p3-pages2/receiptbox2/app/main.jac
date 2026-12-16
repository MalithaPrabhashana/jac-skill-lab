"""Where Receiptbox starts: its command line, the commands it runs, and the status it exits with."""

import argparse;
import re;
import sys;

glob ABOUT: str = "Receiptbox reads photos of shop receipts and tracks what you spend.\n\n"
    "Its receipts are kept in receiptbox.json, in the current folder.";

glob EXITS: str = "exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line, 3 the "
    "model cannot be used";

def month_arg(text: str) -> str;

def make_parser -> argparse.ArgumentParser;

def say(lines: list[str]);

def complain(message: str);

def dispatch(args: argparse.Namespace) -> int;

def typed_lines -> Iterator[str];

def show_text(text: str);

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:len(sys.argv)]));
}
