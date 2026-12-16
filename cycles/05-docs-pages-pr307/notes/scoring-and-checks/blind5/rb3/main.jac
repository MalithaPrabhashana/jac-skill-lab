"""Where receiptbox starts: the command line, its help, what each command prints, and its exit status."""

import argparse;
import sys;

glob OK: int = 0,
     WRONG_NAME: int = 1,
     WRONG_LINE: int = 2,
     NO_MODEL: int = 3;

def parser -> argparse.ArgumentParser;

def run(argv: list[str]) -> int;

def fail(message: str, status: int) -> int;

def table(headers: list[str], rows: list[list[str]], right: list[int]) -> str;

def qty_text(qty: float) -> str;

def show_shops -> int;

def show_receipts -> int;

def show_spent(month: str, group: str) -> int;

def show_where(thing: str) -> int;

def remove(number: int) -> int;

def add_photos(paths: list[str]) -> int;

def prompts -> Iterator[str];

def piped -> Iterator[str];

def talk -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
