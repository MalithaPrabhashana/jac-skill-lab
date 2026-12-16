"""The text planboard prints: lists one a line, one thing shown whole, chains and the schedule."""
import from datetime { date }

def plural(n: int, word: str) -> str;

def status_of(it: Item) -> str;

def size_of(it: Item) -> str;

def names(people: list[Person]) -> str;

def people_of(it: Item) -> str;

def columns(rows: list[list[str]]) -> list[str];

def list_items -> list[str];

def list_people -> list[str];

def list_teams -> list[str];

def wait_text(other: Item, e: WaitsFor) -> str;

def show_item(it: Item) -> list[str];

def role_of(p: Person, it: Item) -> str;

def show_person(p: Person) -> list[str];

def open_leads(p: Person) -> int;

def show_team(t: Team) -> list[str];

def step_lines(found: list[Step], none: str) -> list[str];

def ready_lines(items: list[Item]) -> list[str];

def unowned_line(found: Step) -> str;

def day_text(d: date) -> str;

def schedule_lines(sched: Schedule) -> list[str];

def slip_lines(before: Schedule, after: Schedule, called: str, more: int) -> list[str];
