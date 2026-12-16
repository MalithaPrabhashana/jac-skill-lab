"""The planboard command line: its parser, which command runs, and the status it ends with."""

import argparse;
import os;
import from datetime { date }

obj Outcome {
    has status: int,
        out: str = "",
        err: str = "";
}

glob CHANGES: list[str] = [
    "add-person",
    "add-team",
    "join",
    "add-task",
    "add-approval",
    "add-milestone",
    "done",
    "assign",
    "wait",
    "holiday",
];

def a_name(text: str) -> str;

def working_days(text: str) -> int;

def gap_days(text: str) -> int;

def a_date(text: str) -> str;

def a_slip(text: str) -> str;

def slip_parts(text: str) -> tuple[str, int];

def command(sub: any, called: str, summary: str, detail: str = "") -> argparse.ArgumentParser;

def build_parser -> argparse.ArgumentParser;

def answer(cmd: str, args: any, plan: Plan) -> str;

def start_plan(path: str, project: str, start: str) -> str;

def run(argv: list[str]) -> Outcome;
