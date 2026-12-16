"""Where planboard starts: it runs one command on the plan file and prints what it says."""
import os;
import sys;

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

def plan_file(ns: any) -> str;

def changed(path: str, out: list[str], line: str);

def run_command(ns: any, out: list[str], err: list[str]) -> int;

def run(argv: list[str], out: list[str], err: list[str]) -> int;

with entry:__main__ {
    out: list[str] = [];
    err: list[str] = [];
    code = run(sys.argv[1:], out, err);
    for line in out {
        print(line);
    }
    for line in err {
        print(line, file=sys.stderr);
    }
    sys.exit(code);
}

def parse_slip(text: str) -> tuple[str, int];
