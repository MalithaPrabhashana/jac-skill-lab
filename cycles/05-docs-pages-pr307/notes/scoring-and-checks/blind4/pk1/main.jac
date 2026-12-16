"""The plotkeeper command line: one subcommand per read or change of the garden, and `chat` for the assistant."""

import argparse;
import sys;

glob OK: int = 0;

glob BAD_NAME: int = 1;

glob BAD_LINE: int = 2;

glob NOT_DONE: int = 3;

def make_parser -> argparse.ArgumentParser;

def dispatch(args: any, parser: argparse.ArgumentParser) -> str;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
