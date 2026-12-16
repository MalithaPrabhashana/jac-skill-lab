"""Where plotkeeper starts: its command line, which reads and changes the garden kept in the current folder.

Exit status is 0 when the command worked, 1 when the garden refused it (a wrong name, no room, a harmful
neighbour), and 2 for a wrong command line.
"""

import argparse;
import sys;
import from datetime { date }

glob GARDEN_FILE: str = "plotkeeper.json";

def build_parser -> argparse.ArgumentParser;

def iso_day(text: str) -> str;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
