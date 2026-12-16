"""What each command prints: the plan's lists, one item, person or team, chains, the schedule and the check."""
import from datetime { date }

def table(rows: list[list[str]]) -> list[str];

def plural(count: int, word: str) -> str;

def describe(item: Item) -> str;

def list_items -> list[str];

def list_people -> list[str];

def list_teams -> list[str];

def list_holidays -> list[str];

def show_item(called: str) -> list[str];

def wait_note(link: WaitsFor) -> str;

def show_person(called: str) -> list[str];

def show_team(called: str) -> list[str];

def open_led(person: Person) -> int;

def chain_rows(found: list[Reached]) -> list[str];

def show_blocked_by(called: str) -> list[str];

def show_impact(called: str) -> list[str];

def show_ready -> list[str];

def show_unowned(called: str) -> list[str];

def day_text(day: date) -> str;

def schedule_rows(plan: Schedule, base: Schedule | None) -> list[str];

def show_schedule(slip_item: str, slip_days: int) -> list[str];

def check_lines(path: str, problems: list[str]) -> list[str];
