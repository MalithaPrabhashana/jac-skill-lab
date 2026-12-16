"""Where receiptbox starts: it reads the command line, runs the command on the kept receipts and sets the exit status."""

import argparse;
import datetime;
import re;
import sys;

glob WRONG_NAME: int = 1,
     WRONG_LINE: int = 2,
     NO_MODEL: int = 3;

glob EPILOG: str = """settings, from the environment:
  OPENAI_API_KEY    the OpenAI key the model is asked with
  JAC_LLM_MODEL     the model to ask, in place of gpt-5.4-mini
  JAC_LLM_ADDRESS   a local OpenAI-compatible server to ask instead, such as
                    http://127.0.0.1:11434/v1 (it needs no key)

exit status: 0 it worked, 1 a wrong name or file, 2 a wrong command line,
3 the model cannot be used.

Run `receiptbox COMMAND --help` for a command's own help.""";

def month_arg(text: str) -> str;

def receipt_arg(text: str) -> int;

def parser -> argparse.ArgumentParser;

def money(x: float) -> str;

def count_text(x: float) -> str;

def table(rows: list[list[str]], right: list[int]);

def show_shops;

def show_receipts(month: str);

def show_spent(month: str, group: str);

def show_where(thing: str) -> int;

def show_lines(number: int);

def add_photos(book: Book, paths: list[str]) -> int;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
