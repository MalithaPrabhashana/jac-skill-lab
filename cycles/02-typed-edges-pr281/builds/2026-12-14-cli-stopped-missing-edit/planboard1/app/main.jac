"""Where planboard starts: it reads the command line, runs one command on the plan file, and prints the answer."""
import argparse;
import os;
import sys;

obj Outcome {
    has status: int = 0,
        out: list[str] = [],
        err: list[str] = [];
}

def file_option(p: argparse.ArgumentParser, top: bool);

def command(subs: any, called: str, summary: str, detail: str) -> argparse.ArgumentParser;

def make_parser -> argparse.ArgumentParser;

def pad(text: str, width: int) -> str;

def widest(names: list[str]) -> int;

def state_of(i: Item) -> str;

def who_on(i: Item) -> str;

def estimate_text(i: Item) -> str;

def list_items -> list[str];

def list_people -> list[str];

def list_teams -> list[str];

def open_roles(p: Person) -> list[tuple[Item, str]];

def show_item(i: Item) -> list[str];

def show_person(p: Person) -> list[str];

def show_team(t: Team) -> list[str];

def dispatch(cmd: str, args: any, path: str) -> list[str];

obj UsageError(Exception) {}

def execute(argv: list[str]) -> Outcome;

with entry:__main__ {
    result = execute(sys.argv[1:]);
    for line in result.out {
        print(line);
    }
    for line in result.err {
        print(line, file=sys.stderr);
    }
    sys.exit(result.status);
}
