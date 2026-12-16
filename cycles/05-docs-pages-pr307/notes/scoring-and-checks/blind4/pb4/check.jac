"""What is wrong with a plan file as written, a person's hand edits included: every problem but loops, one a line."""
import from datetime { date }

def is_whole(v: any) -> bool;

def is_day(v: any) -> bool;

def names_in(raw: dict[str, any], key: str, what: str, problems: list[str]) -> list[str];

def json_text(v: any) -> str;

def check_top(raw: dict[str, any], problems: list[str]);

def check_people(raw: dict[str, any], problems: list[str]) -> set[str];

def check_teams(raw: dict[str, any], people: set[str], problems: list[str]);

def check_person_field(
    r: dict[str, any], key: str, label: str, people: set[str], problems: list[str]
);

def check_item(r: dict[str, any], people: set[str], problems: list[str]);

def check_waits(r: dict[str, any], items: set[str], problems: list[str]);

def check_items(raw: dict[str, any], people: set[str], problems: list[str]);

def raw_problems(raw: dict[str, any]) -> list[str];
