"""Where planboard starts: the command line, its help, and the exit status of each command."""
import argparse;
import sys;

obj Outcome {
    has status: int = 0,
        out: list[str] = [],
        err: list[str] = [];
}

def make_parser -> any;

def command(subs: any, called: str, summary: str, details: str) -> any;

def dispatch(s: Session, cmd: str, args: any);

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
