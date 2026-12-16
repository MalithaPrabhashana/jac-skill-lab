"""The plotkeeper command line: each command reads or changes the garden in the current folder, or starts a chat."""

import argparse;
import sys;
import from datetime { date }

glob EXIT_OK: int = 0;

glob EXIT_WRONG_NAME: int = 1;

glob EXIT_USAGE: int = 2;

glob EXIT_REFUSED: int = 3;

def build_parser -> argparse.ArgumentParser;

def date_arg(text: str) -> date;

def day_of(given: date | None) -> date;

def show_beds(g: Garden) -> int;

def show_bed(g: Garden, name: str) -> int;

def show_plants(g: Garden) -> int;

def show_companions(g: Garden, name: str) -> int;

def run(argv: list[str], folder: str = "") -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
