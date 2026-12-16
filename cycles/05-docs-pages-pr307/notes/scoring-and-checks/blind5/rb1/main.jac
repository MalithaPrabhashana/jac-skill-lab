"""Where receiptbox starts: the command line, what each command prints, and the status it exits with."""

import argparse;
import os;
import re;
import sys;

glob EXIT_OK: int = 0,
     EXIT_NOT_FOUND: int = 1,
     EXIT_USAGE: int = 2,
     EXIT_MODEL: int = 3;

def make_parser -> argparse.ArgumentParser;
def run(argv: list[str]) -> int;
def fail(message: str, status: int) -> int;
def amount(x: float) -> str;
def quantity(q: float) -> str;
def show_shops -> int;
def show_receipts(month: str) -> int;
def show_spent(month: str, group: str) -> int;
def show_where(called: str) -> int;
def do_delete(num: str) -> int;
def do_add(paths: list[str]) -> int;

with entry:__main__ {
    status = EXIT_OK;
    try {
        status = run(sys.argv[1:]);
    } except KeyboardInterrupt {
        status = 130;
    } except OSError as e {
        status = fail(str(e), EXIT_NOT_FOUND);
    }
    sys.exit(status);
}
