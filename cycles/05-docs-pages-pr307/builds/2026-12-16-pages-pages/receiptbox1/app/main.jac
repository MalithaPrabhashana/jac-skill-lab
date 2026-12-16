"""The receiptbox command line: each command, its help, the data file in the current folder, and the exit statuses.

Exit statuses: 0 when it worked, 1 for a wrong name or file, 2 for a wrong command line, 3 when the model cannot be used.
"""

import argparse;
import os;
import sys;

glob DATA_FILE: str = "receiptbox.json";

def month_arg(text: str) -> str;
def make_parser -> argparse.ArgumentParser;
def data_path -> str;
def fail(message: str, status: int) -> int;
def run(argv: list[str]) -> int;
def do_command(args: argparse.Namespace) -> int;
def do_add(photos: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
