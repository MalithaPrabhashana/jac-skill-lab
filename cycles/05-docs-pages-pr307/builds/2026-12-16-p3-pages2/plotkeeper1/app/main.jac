"""Where plotkeeper starts: the command line, its help, and its exit statuses (0 done, 1 refused, 2 bad usage)."""

import argparse;
import sys;
import from datetime { date }

def build_parser -> argparse.ArgumentParser;

def parse_day(text: any, today: date) -> date;

obj BadDate(Exception) {}

def run(argv: list[str], path: str) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:], default_path()));
}
