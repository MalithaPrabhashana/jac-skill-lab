"""The receiptbox command line: its commands, their help, what they print and the status each exits with.

Status 0 is success, 1 a wrong name or file, 2 a wrong command line, 3 a model that cannot be used.
"""

import argparse;
import re;
import sqlite3;
import sys;
import from stdjac { ByError, ByEventKind, Message }

glob DATA_FILE: str = "receiptbox.db";

def month_arg(text: str) -> str;
def build_parser -> argparse.ArgumentParser;
def run(argv: list[str], data: str = DATA_FILE) -> int;
def dispatch(args: any, book: Book) -> int;
def table(rows: list[list[str]], right: list[int] = []);
def amount(value: float) -> str;
def count(value: float) -> str;
def setup_model(book: Book);
def cmd_add(book: Book, paths: list[str]) -> int;
def cmd_shops(book: Book) -> int;
def cmd_receipts(book: Book, month: str) -> int;
def cmd_show(book: Book, id: int) -> int;
def cmd_spent(book: Book, month: str, per: str) -> int;
def cmd_where(book: Book, thing: str) -> int;
def cmd_delete(book: Book, id: int) -> int;
def cmd_ask(book: Book, question: str) -> int;
def answer(desk: Desk, text: str, history: list[Message]);
def cmd_config(book: Book, key: str, value: str, unset: bool) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
