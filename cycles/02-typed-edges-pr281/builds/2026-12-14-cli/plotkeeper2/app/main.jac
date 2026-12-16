"""Where plotkeeper starts: the command line, which runs one command on the garden kept in the current folder."""

import argparse;
import os;
import sys;
import from datetime { date }

glob GARDEN_FILE: str = "plotkeeper.json";

glob EPILOG: str = """exit status:
  0  it worked
  1  a name was wrong: no such bed, plant or planting
  2  the command line was wrong
  3  the garden refused: no room in the bed, a plant that harms its neighbours
     without --force, a name already taken, or the assistant could not be reached

The garden is kept in ./plotkeeper.json, in the folder plotkeeper is run from.
PLOTKEEPER_TODAY=YYYY-MM-DD makes plotkeeper take that day as today.
`plotkeeper COMMAND --help` explains a command.""";

def build_parser -> argparse.ArgumentParser;
def today_from_env -> date;
def dispatch(keeper: Keeper, args: any) -> str;
def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
