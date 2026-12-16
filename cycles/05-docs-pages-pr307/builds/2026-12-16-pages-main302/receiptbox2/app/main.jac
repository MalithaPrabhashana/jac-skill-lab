"""Where receiptbox starts: the command line, its commands and how each one's answer is printed."""

import argparse;
import os;
import sys;

glob BOX_FILE: str = "receiptbox.json";

def month_arg(text: str) -> str;

def number_arg(text: str) -> int;

def amount(v: float) -> str;

def qty(q: float) -> str;

def table(rows: list[list[str]], right: list[int]);

def build_parser -> argparse.ArgumentParser;

def show_shops;

def show_receipts;

def show_spent(month: str, split: str);

def show_where(thing: str);

def show_delete(number: int, path: str);

def show_add(photos: list[str], path: str);

def show_ask;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:len(sys.argv)]));
}
