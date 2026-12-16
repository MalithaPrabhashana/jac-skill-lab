"""The command line: parses what was asked, runs it against the plan file, and gives the exit status."""

import argparse;
import io;
import re;
import sys;

glob MUTATING: list[str] = [
    "add",
    "join",
    "leave",
    "done",
    "reopen",
    "assign",
    "unassign",
    "wait",
    "unwait",
];

def day_arg(text: str) -> str;
def count_arg(text: str) -> int;
def build_parser -> argparse.ArgumentParser;
def add_commands(sub: any, common: argparse.ArgumentParser);
def add_link_commands(sub: any, common: argparse.ArgumentParser);
def add_chain_commands(sub: any, common: argparse.ArgumentParser);
def slip_arg(text: str) -> tuple[str, int];
def add_schedule_commands(sub: any, common: argparse.ArgumentParser);
def dispatch(args: any) -> list[str];
def run(argv: list[str]) -> int;
def run_captured(argv: list[str]) -> tuple[int, str, str];
