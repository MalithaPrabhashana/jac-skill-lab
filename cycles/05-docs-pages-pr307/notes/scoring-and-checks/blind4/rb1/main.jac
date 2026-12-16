"""Where receiptbox starts: its command line, each command's output, and the status it exits with."""

import argparse;
import os;
import re;
import sys;
import from stdjac { ByError, ByEventKind, CodecError, Message }

glob OK: int = 0,
     WRONG_NAME: int = 1,
     WRONG_USE: int = 2,
     NO_MODEL: int = 3;

def money(amount: float) -> str;

def amount_text(q: float) -> str;

def say_error(text: str);

def build_parser -> argparse.ArgumentParser;

def month_arg(text: str) -> str;

def receipt_number(text: str) -> int;

def show_shops -> int;

def show_receipts(month: str) -> int;

def print_receipt(number: int);

def show_receipt(text: str) -> int;

def add_photos(paths: list[str]) -> int;

def chat -> int;

def show_spent(month: str, grouping: str) -> int;

def show_where(name: str) -> int;

def delete_receipt(text: str) -> int;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
