"""Where plotkeeper starts: the command line, which reads and changes the garden kept in the current folder."""

import argparse;
import sys;

glob ABOUT: str = """Plotkeeper keeps track of a vegetable garden: its beds, what is planted
where and when, which plants help or harm each other in a bed, and when
each planting needs water.

The garden is kept in plotkeeper.json in the current folder (or in the file
PLOTKEEPER_FILE names). A new garden starts with a built-in list of plants
and of pairs that help or harm each other.""";

glob STATUSES: str = """exit status:
  0  it worked
  1  a wrong name: no such bed, plant or planting
  2  a wrong command line: a missing or bad argument, a bad number or date
  3  refused: the bed is full, the name is taken, or the plant harms a
     neighbour (plant --anyway goes ahead)

Run `plotkeeper COMMAND --help` for what each command takes.""";

def build_parser -> argparse.ArgumentParser;

def day_or_today(given: str) -> str;

def run_command(args: any, path: str) -> str;

def fail(message: str, status: int);

with entry:__main__ {
    args = build_parser().parse_args(sys.argv[1:]);
    path = garden_file();
    try {
        load_garden(path);
        if str(args.command) == "chat" {
            sys.exit(chat(path));
        }
        print(run_command(args, path));
    } except UnknownName as e {
        fail(str(e), 1);
    } except BadValue as e {
        fail(str(e), 2);
    } except Refused as e {
        fail(str(e), 3);
    }
}
