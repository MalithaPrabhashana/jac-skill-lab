"""Where plotkeeper starts: the command line, its plain commands, and the exit status each outcome gives."""
import argparse;
import sys;

glob EXIT_OK: int = 0,
     EXIT_NAME: int = 1,
     EXIT_USAGE: int = 2,
     EXIT_REFUSED: int = 3;

def day_arg(text: str) -> str;

def positive(text: str) -> int;

def make_parser -> argparse.ArgumentParser;

def run_command(args: any) -> str;

def main(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(main(sys.argv[1:]));
}
