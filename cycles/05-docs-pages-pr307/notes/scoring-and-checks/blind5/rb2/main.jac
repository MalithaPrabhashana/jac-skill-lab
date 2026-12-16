"""Where receiptbox starts: its command line, what each command prints, and the status the program ends with."""

import os;
import re;
import sys;
import argparse;
import textwrap;
import sqlite3;

glob DB_NAME: str = "receiptbox.db";

glob ABOUT: str = "Read photos of shop receipts and keep track of what you spend.";

glob SETTINGS: str = """Everything is kept in receiptbox.db in the current folder.

The model:
  OPENAI_API_KEY    the OpenAI key (needed unless JAC_LLM_ADDRESS names a local server)
  JAC_LLM_MODEL     the model to ask, in place of the one set in jac.toml (gpt-5.4-mini)
  JAC_LLM_ADDRESS   an OpenAI-compatible server to ask instead, such as
                    http://localhost:11434/v1 for Ollama

Exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line,
3 the model could not be used.""";

def month_arg(text: str) -> str;

def make_parser -> argparse.ArgumentParser;

def shops_text(rows: list[ShopRow]) -> str;

def receipts_text(rows: list[ReceiptRow]) -> str;

def spent_text(rows: list[Total], month: str, group: str) -> str;

def where_text(found: list[ThingPrices]) -> str;

def fail(message: str, status: int) -> int;

def added_text(receipt_id: int, r: ReadReceipt) -> str;

def add_photos(store: Store, paths: list[str]) -> int;

def run(argv: list[str], folder: str) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:len(sys.argv)], os.getcwd()));
}
