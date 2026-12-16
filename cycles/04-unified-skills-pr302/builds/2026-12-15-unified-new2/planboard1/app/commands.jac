"""What each command does to the plan and the lines it answers with."""

def columns(rows: list[list[str]]) -> list[str];

def days_text(n: int) -> str;

def size_text(i: Item) -> str;

def who_text(i: Item) -> str;

def ensure_new_item(plan: Plan, called: str);

def add_task(plan: Plan, called: str, estimate: int, title: str) -> list[str];

def add_approval(plan: Plan, called: str, approver: str, title: str) -> list[str];

def add_milestone(plan: Plan, called: str, title: str) -> list[str];

def add_person(plan: Plan, called: str) -> list[str];

def add_team(plan: Plan, called: str) -> list[str];

def join_team(plan: Plan, who: str, team_name: str) -> list[str];

def leave_team(plan: Plan, who: str, team_name: str) -> list[str];

def mark_done(plan: Plan, called: str, done: bool) -> list[str];

def add_holidays(plan: Plan, days: list[str]) -> list[str];

def remove_holidays(plan: Plan, days: list[str]) -> list[str];

def list_items(plan: Plan, open_only: bool) -> list[str];

def list_people(plan: Plan) -> list[str];

def list_teams(plan: Plan) -> list[str];

def list_holidays(plan: Plan) -> list[str];

def show_item(plan: Plan, called: str) -> list[str];

def show_person(plan: Plan, who: str) -> list[str];

def role_of(p: Person, i: Item) -> str;

def show_team(plan: Plan, team_name: str) -> list[str];

def wait_rows(pairs: list[tuple[Item, WaitsFor]]) -> list[str];

def assign(plan: Plan, called: str, who: str, role: str | None) -> list[str];

def unassign(plan: Plan, called: str, who: str) -> list[str];

def add_wait(plan: Plan, called: str, on: str, gap: int, reason: str) -> list[str];

def remove_wait(plan: Plan, called: str, on: str) -> list[str];

def steps_text(n: int) -> str;

def chain_rows(found: list[tuple[Item, int]]) -> list[str];

def show_blocked_by(plan: Plan, called: str) -> list[str];

def show_impact(plan: Plan, called: str) -> list[str];

def show_ready(plan: Plan) -> list[str];

def show_unowned(plan: Plan, called: str) -> list[str];

def show_schedule(plan: Plan, what_if: str | None, extra: int) -> list[str];

def problems_in(loaded: Loaded) -> list[str];
