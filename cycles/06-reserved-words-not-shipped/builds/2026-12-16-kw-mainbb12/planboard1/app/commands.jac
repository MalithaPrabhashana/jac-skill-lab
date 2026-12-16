"""What each planboard command does to the plan, and the lines it prints."""
import os;
import from datetime { date }

obj Session {
    has path: str,
        out: list[str] = [],
        err: list[str] = [],
        status: int = 0;

    def say(line: str);
    def warn(line: str);
    def load(changing: bool) -> Plan;
    def save(plan: Plan);
}

def table(rows: list[list[str]]) -> list[str];

def plain_name(text: str, what: str) -> str;

def status_of(i: Item) -> str;

def owner_text(i: Item) -> str;

def init_plan(s: Session, project: str, start: str, force: bool);

def add_person(s: Session, called: str);

def add_team(s: Session, called: str);

def join_team(s: Session, who: str, team: str);

def add_item(s: Session, called: str, kind: str, estimate: int, approver: str);

def mark_done(s: Session, called: str, undo: bool);

def add_holiday(s: Session, day: str);

def list_items(s: Session);

def list_people(s: Session);

def list_teams(s: Session);

def list_holidays(s: Session);

def show_item(s: Session, called: str);

def assign(s: Session, called: str, who: str, role: str);

def unassign(s: Session, called: str, who: str);

def add_wait(s: Session, called: str, on: str, gap: int, reason: str);

def remove_wait(s: Session, called: str, on: str);

def wait_line(waiter: Item, on: Item, other: Item) -> str;

def show_person(s: Session, who: str);

def show_team(s: Session, called: str);

def step_rows(found: list[Step]) -> list[str];

def show_blocked_by(s: Session, called: str);

def show_impact(s: Session, called: str);

def show_ready(s: Session);

def show_unowned(s: Session, called: str);

obj UsageError(Exception) {}

def slip_of(text: str) -> tuple[str, int];

def day_text(d: date) -> str;

def show_schedule(s: Session, slip: str | None);

def all_problems(loaded: Loaded) -> list[str];

def check_plan(s: Session);
