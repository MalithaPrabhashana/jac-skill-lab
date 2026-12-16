"""Where plotkeeper starts: its command line, which reads and changes the garden kept in the current folder."""

import argparse;
import sys;
import from datetime { date }

glob CHANGES: list[str] = [
    "add-bed",
    "remove-bed",
    "add-plant",
    "add-pair",
    "plant",
    "unplant",
    "watered",
];

def parser -> argparse.ArgumentParser;

def run(argv: list[str]) -> int;

def perform(command: str, args: argparse.Namespace, today: str) -> str;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
