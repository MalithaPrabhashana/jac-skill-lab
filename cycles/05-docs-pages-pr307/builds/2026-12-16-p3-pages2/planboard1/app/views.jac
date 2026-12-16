"""The plain text each command prints: lists one item a line, and the pages that show one item, person or team."""
import from datetime { date }

def plural(n: int, word: str) -> str;

def table(rows: list[list[str]]) -> list[str];

def state_of(i: Item) -> str;

def size_of(i: Item) -> str;

def item_rows(items: list[Item]) -> list[list[str]];

def list_items(plan: Plan) -> list[str];

def list_people(plan: Plan) -> list[str];

def list_teams(plan: Plan) -> list[str];

def wait_rows(i: Item, forward: bool) -> list[list[str]];

def show_item(plan: Plan, called: str) -> list[str];

def show_person(plan: Plan, called: str) -> list[str];

def show_team(plan: Plan, called: str) -> list[str];

def step_lines(steps: list[Step], empty: str) -> list[str];

def ready_lines(items: list[Item]) -> list[str];

def unowned_lines(called: str, found: Step | None) -> list[str];

def when(d: date) -> str;

def schedule_lines(plan: Plan, sched: Schedule) -> list[str];

def what_if_lines(
    plan: Plan, called: str, more: int, before: Schedule, after: Schedule
) -> list[str];
