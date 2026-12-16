"""Where receiptbox starts: the command line, what each command prints, and the exit status it ends with."""

import argparse;
import os;
import sys;
import time;
import from stdjac { ByError, ByEventKind, CodecError }

glob OK: int = 0,
     WRONG_NAME: int = 1,
     WRONG_USAGE: int = 2,
     NO_MODEL: int = 3,
     BOOK_FILE: str = "receiptbox.json";

obj Failed(Exception) {
    has status: int,
        text: str;
}

def parser -> argparse.ArgumentParser;
def run(argv: list[str]) -> int;
def open_book -> Book;
def say(text: str);
def complain(text: str);
def money(x: float) -> str;
def amount(q: float) -> str;
def table(rows: list[list[str]], right: list[int]) -> list[str];
def line_table(r: ReceiptRow) -> list[str];
def receipt_number(text: str) -> int;
def lines_of(r: Reading) -> list[Line];
def cmd_add(args: argparse.Namespace) -> int;
def ask_one(question: str) -> int;
def cmd_ask(args: argparse.Namespace) -> int;
def cmd_shops(args: argparse.Namespace) -> int;
def cmd_receipts(args: argparse.Namespace) -> int;
def cmd_spent(args: argparse.Namespace) -> int;
def cmd_where(args: argparse.Namespace) -> int;
def cmd_delete(args: argparse.Namespace) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
