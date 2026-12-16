"""The plain command line: it parses a plotkeeper command, runs it on the garden, and gives the exit status."""
import argparse;
import sys;
import from datetime { date }

glob EPILOG: str = "exit status: 0 when it worked, 1 for a wrong name (or a change the garden "
    "refuses), 2 for a wrong command line.\n"
    "The garden is kept in plotkeeper.json in the current folder.";

def date_arg(text: str) -> str;
def build_parser -> argparse.ArgumentParser;
def fail(message: str) -> int;
def dispatch(args: any) -> int;
def run(argv: list[str]) -> int;
