"""Where plotkeeper starts: the command line, each command's help, and its exit status."""
import argparse;
import os;
import sys;

glob EPILOG: str = """exit status:
  0  it worked
  1  a wrong name: no such bed or plant, or a name already taken
  2  a wrong command line
  3  it could not be done: a full bed, a bad neighbour, a contradiction,
     or no OPENAI_API_KEY for chat

The garden is kept in plotkeeper.json in the current folder.
`plotkeeper COMMAND --help` explains a command.""";

def positive(text: str) -> int;

def day(text: str) -> str;

def command_line -> argparse.ArgumentParser;

def perform(args: any, path: str) -> str;

def run_cli(argv: list[str], path: str) -> int;

with entry:__main__ {
    sys.exit(run_cli(sys.argv[1:], os.path.join(os.getcwd(), GARDEN_FILE)));
}
