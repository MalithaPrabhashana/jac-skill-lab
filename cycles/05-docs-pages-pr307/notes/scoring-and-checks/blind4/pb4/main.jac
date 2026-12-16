"""Where planboard starts: it reads the command line, runs the command on the plan file, and prints what it found."""
import argparse;
import os;
import sys;

glob ABOUT: str = "Keep a project plan in a JSON file and answer questions about it: what holds an "
    "item up, what slips with it, and when the project can finish.";

glob CHANGES: set[str] = {"add", "join", "done", "assign", "unassign", "wait"};

glob FILE_HELP: str = "the plan file (default: plan.json in the current folder)";

def file_option -> argparse.ArgumentParser;

def build_parser -> argparse.ArgumentParser;

obj UsageError(Exception) {}

def parse_what_if(text: str) -> tuple[str, int];

def plan_path(args: any) -> str;

def run_init(args: any, path: str) -> list[str];

def run_add(plan: Plan, args: any) -> list[str];

def run_command(args: any, path: str) -> list[str];

def run(argv: list[str]) -> int;

def check_file(path: str) -> list[str];

def with_loop(i: Item, steps: list[Step], empty: str) -> list[str];

with entry:__main__ {
    sys.exit(run(sys.argv[1:]));
}
