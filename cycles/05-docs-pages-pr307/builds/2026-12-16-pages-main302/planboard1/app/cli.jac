"""The command line: every command, its arguments and help, and the checks of what was typed."""
import argparse;
import re;
import from datetime { date }

obj UsageError(Exception) {}

glob NAME_RE: str = "^[A-Za-z0-9][A-Za-z0-9_.-]*$";

def command(
    sub: any, called: str, common: argparse.ArgumentParser, summary: str, details: str
) -> argparse.ArgumentParser;

def make_parser -> argparse.ArgumentParser;

def check_name(called: str) -> str;

def check_day(text: str) -> str;

def check_count(n: int, what: str) -> int;
