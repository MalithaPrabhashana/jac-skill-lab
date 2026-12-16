import argparse;
import os;
import sys;
import from datetime { date }

def day_arg(text: str) -> date;

def days_from(text: str, least: int) -> int;

def estimate_arg(text: str) -> int;

def open_plan(args: any) -> Plan;

def keep(plan: Plan, args: any, said: str);

def show(lines: list[str]);

def do_init(args: any);

def do_add_person(args: any);

def do_add_team(args: any);

def do_join(args: any);

def do_add_task(args: any);

def do_add_approval(args: any);

def do_add_milestone(args: any);

def do_add_holiday(args: any);

def do_done(args: any);

def do_items(args: any);

def do_people(args: any);

def do_teams(args: any);

def do_holidays(args: any);

def do_show(args: any);

def build_parser -> argparse.ArgumentParser;

def run(argv: list[str]) -> int;

def gap_arg(text: str) -> int;

def do_assign(args: any);

def do_wait(args: any);

def do_person(args: any);

def do_team(args: any);

def do_blocked_by(args: any);

def do_impact(args: any);

def do_ready(args: any);

def do_unowned(args: any);

obj Slip {
    has item: str,
        days: int;
}

def slip_arg(text: str) -> Slip;

def do_schedule(args: any);

def do_check(args: any);
