"""Where plotkeeper starts: the command line, its help, and the exit status of each command."""

import argparse;
import os;
import sys;

glob EPILOG: str = """examples:
  plotkeeper add-bed "bed 2" --room 6
  plotkeeper plant "bed 2" tomato 3
  plotkeeper water
  plotkeeper fits "bed 2"
  plotkeeper affected basil
  plotkeeper chat

The garden is kept in plotkeeper.json in the current folder.
Exit status: 0 when it worked, 1 for a wrong name or a refused change, 2 for a wrong command line.""";

def parser -> argparse.ArgumentParser;

def run(argv: list[str], folder: str) -> int;

def command(args: any) -> int;

with entry:__main__ {
    sys.exit(run(sys.argv[1:], os.getcwd()));
}
