"""Where plotkeeper starts: the command line, its commands and their exit statuses."""
import argparse;
import sys;

def build_parser -> argparse.ArgumentParser;
def run(argv: list[str]) -> int;
def dispatch(parser: argparse.ArgumentParser, args: any) -> int;
def fail(message: str) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
