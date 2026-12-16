"""Where plotkeeper starts: the command line, each command a read or a change of the garden kept in the folder.

Exit status: 0 when the command worked, 1 for a name the garden does not know or a change it refuses, 2 for a
wrong command line.
"""

import argparse;
import sys;

def build_parser -> argparse.ArgumentParser;

def say_error(message: str);

def show_beds;

def show_plants;

def show_relations(plant_name: str);

def act(args: any) -> int;

def run(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
