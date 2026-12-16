"""Where plotkeeper starts: the command line, each command's help, and the exit status it ends with."""

import argparse;
import sys;
import from datetime { date }

glob GARDEN_FILE: str = "plotkeeper.json";

def build_parser -> argparse.ArgumentParser;

def today_or(day: str) -> str;

def run(argv: list[str], path: str) -> int;

def run_command(g: Garden, command: str, args: any) -> bool;

with entry:__main__ {
    sys.exit(run(sys.argv[1:], GARDEN_FILE));
}
