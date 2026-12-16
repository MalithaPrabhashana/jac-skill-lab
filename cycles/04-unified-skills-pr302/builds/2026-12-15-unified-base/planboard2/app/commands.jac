"""What each planboard command does to the plan, and the text it answers with."""

import from datetime { date }

def plural(n: int, word: str) -> str;

def add_person(plan: Plan, called: str) -> str;

def add_team(plan: Plan, called: str) -> str;

def join_team(plan: Plan, who: str, called: str) -> str;

def fresh_item_name(plan: Plan, called: str);

def add_task(plan: Plan, called: str, estimate: int) -> str;

def add_approval(plan: Plan, called: str, approver: str) -> str;

def add_milestone(plan: Plan, called: str) -> str;

def mark_done(plan: Plan, called: str) -> str;

def list_items(plan: Plan) -> str;

def list_people(plan: Plan) -> str;

def list_teams(plan: Plan) -> str;

def show_item(plan: Plan, called: str) -> str;

def assign(plan: Plan, called: str, who: str, role: str) -> str;

def wait_for(plan: Plan, waiter: str, blocker: str, gap: int, reason: str) -> str;

def wait_text(gap: int, reason: str) -> str;

def link_text(after: Item, before: Item) -> str;

def show_person(plan: Plan, who: str) -> str;

def show_team(plan: Plan, called: str) -> str;

def state_of(item: Item) -> str;

def step_lines(found: list[Step]) -> list[str];

def blocked_by(plan: Plan, called: str) -> str;

def impact(plan: Plan, called: str) -> str;

def ready(plan: Plan) -> str;

def unowned(plan: Plan, called: str) -> str;

def add_holiday(plan: Plan, day: str, label: str) -> str;

def list_holidays(plan: Plan) -> str;

def calendar_for(plan: Plan) -> Calendar;

def slot_dates(cal: Calendar, slot: Slot) -> tuple[str, str];

def finish_day(cal: Calendar, end: int) -> str;

def schedule(plan: Plan, slipped: str = "", extra: int = 0) -> str;

def problems_of(loaded: Loaded) -> list[str];

def check(path: str, problems: list[str]) -> str;
