import argparse;
import sys;
import from datetime { date }

obj Answer {
    has lines: list[str],
        status: int = 0;
}

obj Command {
    has name: str,
        about: str,
        run: Callable[[str, argparse.Namespace], Answer],
        takes: list[str] = [],
        more: str = "";
}

glob ARGUMENTS: dict[str, str] = {
    "project": "name of the project",
    "person": "name of a person",
    "team": "name of a team",
    "item": "name of an item",
    "other": "name of the item it waits for",
};

def day_arg(text: str) -> date;

def whole_arg(text: str) -> int;

def positive_arg(text: str) -> int;

def do_init(path: str, args: argparse.Namespace) -> Answer;

def do_add_person(path: str, args: argparse.Namespace) -> Answer;

def do_add_team(path: str, args: argparse.Namespace) -> Answer;

def do_join(path: str, args: argparse.Namespace) -> Answer;

def do_add_task(path: str, args: argparse.Namespace) -> Answer;

def do_add_approval(path: str, args: argparse.Namespace) -> Answer;

def do_add_milestone(path: str, args: argparse.Namespace) -> Answer;

def do_add_holiday(path: str, args: argparse.Namespace) -> Answer;

def do_done(path: str, args: argparse.Namespace) -> Answer;

def do_items(path: str, args: argparse.Namespace) -> Answer;

def do_people(path: str, args: argparse.Namespace) -> Answer;

def do_teams(path: str, args: argparse.Namespace) -> Answer;

def do_show(path: str, args: argparse.Namespace) -> Answer;

def commands -> list[Command];

def add_options(name: str, p: argparse.ArgumentParser);

def parser -> argparse.ArgumentParser;

def planboard(argv: list[str]) -> int;

with entry:__main__ {
    sys.exit(planboard(sys.argv[1:]));
}

def do_person(path: str, args: argparse.Namespace) -> Answer;

def do_team(path: str, args: argparse.Namespace) -> Answer;

def do_assign(path: str, args: argparse.Namespace) -> Answer;

def do_wait(path: str, args: argparse.Namespace) -> Answer;

def do_blocked_by(path: str, args: argparse.Namespace) -> Answer;

def do_impact(path: str, args: argparse.Namespace) -> Answer;

def do_ready(path: str, args: argparse.Namespace) -> Answer;

def do_unowned(path: str, args: argparse.Namespace) -> Answer;

obj Delay {
    has item: str,
        days: int;
}

def delay_arg(text: str) -> Delay;

def do_schedule(path: str, args: argparse.Namespace) -> Answer;

def do_check(path: str, args: argparse.Namespace) -> Answer;
