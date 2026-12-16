"""The plotkeeper command line: each command reads or changes the garden kept in the current folder."""

import argparse;
import sys;
import from datetime { date }

def count_arg(text: str) -> int;

def day_arg(text: str) -> str;

def build_parser -> argparse.ArgumentParser;

def run(argv: list[str]) -> int;

def main(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(main(sys.argv[1:]));
}
