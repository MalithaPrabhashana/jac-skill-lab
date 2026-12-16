"""Where receiptbox starts: the command line, each command's output, and the exit status it ends with."""

import argparse;
import configparser;
import json;
import os;
import sys;
import textwrap;
import from datetime { date }
import from stdjac { ByError, ByEvent, CodecError, Message }

glob DATA_FILE: str = "receiptbox.json",
     SETTINGS_FILE: str = "receiptbox.ini",
     MODEL_HELP: str = """The model:
  Receipts are read, and questions answered, by an OpenAI model, with the key in
  OPENAI_API_KEY. To use another model, or a local OpenAI-compatible server, write
  receiptbox.ini in the current folder:

    [model]
    name = gpt-5.4-mini
    address = http://localhost:11434/v1

  JAC_LLM_MODEL and JAC_LLM_ADDRESS in the environment win over the file. With an
  address set, no key is needed.""",
     OK: int = 0,
     WRONG_NAME: int = 1,
     WRONG_COMMAND: int = 2,
     NO_MODEL: int = 3;

obj ModelSettings {
    has name: str = "",
        address: str = "";
}

obj Failure(Exception) {
    has message: str,
        status: int;
}

def say_error(message: str);
def money(amount: float) -> str;
def table(rows: list[list[str]], right: list[int]);
def month_arg(text: str) -> str;
def receipt_number(text: str) -> int;
def make_parser -> argparse.ArgumentParser;
def show_shops -> int;
def show_receipts(text: str | None) -> int;
def show_spent(month: str, group: str) -> int;
def show_where(thing: str) -> int;
def delete(text: str) -> int;
def model_settings -> ModelSettings;
def prepare_model -> ModelSettings;
def model_problem(e: Exception) -> str;
def api_message(text: str) -> str;
def add(paths: list[str]) -> int;
def questions -> Iterator[str];
def write_now(text: str);
def chat -> int;
def dispatch(args: argparse.Namespace) -> int;
def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
