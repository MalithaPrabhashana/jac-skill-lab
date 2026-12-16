"""Where planboard starts: it reads the command line, runs one command on the plan file and sets the exit status."""

import os;
import sys;

glob CHANGES: set[str] = {
    "add-person",
    "add-team",
    "join",
    "leave",
    "add-task",
    "add-approval",
    "add-milestone",
    "done",
    "reopen",
    "assign",
    "unassign",
    "approver",
    "wait",
    "unwait",
    "add-holiday",
    "remove-holiday",
};

def dispatch(args: any, s: Session);

def run_cli(argv: list[str], out: list[str], err: list[str]) -> int;

with entry:__main__ {
    out: list[str] = [];
    err: list[str] = [];
    code = run_cli(sys.argv[1:], out, err);
    for line in out {
        print(line);
    }
    for line in err {
        print(line, file=sys.stderr);
    }
    sys.exit(code);
}
