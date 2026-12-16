"""The command line: plotkeeper's commands, their help, and the exit status each ends with."""

import argparse;
import sys;

glob OK: int = 0,
     WRONG_NAME: int = 1,
     BAD_LINE: int = 2,
     REFUSED: int = 3;

glob EXIT_HELP: str = "exit status: 0 it worked, 1 a wrong name (no such bed or plant, or the name "
    "is taken), 2 a wrong command line, 3 refused (no room, plants that harm each other, an "
    "unreadable garden file)";

def count_arg(text: str) -> int;

def size_arg(text: str) -> int;

def build_parser -> argparse.ArgumentParser;

def fail(message: str, status: int) -> int;

def do_command(args: any) -> int;

def run(argv: list[str]) -> int;
