"""Where receiptbox starts: it reads the command line, runs the command it names and gives its exit status."""

import argparse;
import os;
import re;
import sys;

glob WRONG_NAME: int = 1,
     WRONG_LINE: int = 2,
     NO_MODEL: int = 3;

def month_arg(text: str) -> str;

def qty_text(q: float) -> str;

def table(rows: list[list[str]], right: list[int]);

def parser -> argparse.ArgumentParser;

def show_shops -> int;

def show_receipts(month: str, lines: bool) -> int;

def show_spent(month: str, group: str) -> int;

def show_where(thing: str) -> int;

def show_add(paths: list[str]) -> int;

def show_delete(number: int) -> int;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
