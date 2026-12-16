import argparse;
import os;
import sys;
import from datetime { date }

def one_name(text: str) -> str;

def one_date(text: str) -> date;

def whole(text: str, least: int) -> int;

def one_or_more(text: str) -> int;

def show(lines: list[str]);

def run_init(args: any);

def run_add_person(args: any);

def run_add_team(args: any);

def run_join(args: any);

def run_add_task(args: any);

def run_add_approval(args: any);

def run_add_milestone(args: any);

def run_add_holiday(args: any);

def run_done(args: any);

def run_items(args: any);

def run_people(args: any);

def run_teams(args: any);

def run_show(args: any);

obj Delay {
    has item: str,
        extra: int;
}

def one_delay(text: str) -> Delay;

def run_schedule(args: any);

def run_check(args: any);

obj CommandLine {
    has parser: argparse.ArgumentParser postinit,
        commands: any postinit;

    def postinit;

    def command(called: str, does: str, run: Callable[[any], None]) -> argparse.ArgumentParser;

    def plan_commands;

    def people_commands;

    def chain_commands;

    def schedule_commands;
}

def run(argv: list[str]) -> int;

def run_assign(args: any);

def run_wait(args: any);

def run_person(args: any);

def run_team(args: any);

def any_number(text: str) -> int;

def one_line(text: str) -> str;

def run_blocked_by(args: any);

def run_impact(args: any);

def run_ready(args: any);

def run_unowned(args: any);
