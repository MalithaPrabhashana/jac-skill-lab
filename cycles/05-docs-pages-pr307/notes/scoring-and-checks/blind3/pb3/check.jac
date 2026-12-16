"""Checks a plan file as written, by hand or not: every loop, wrong kind of item, missing name and bad value."""
import from datetime { date }

glob KINDS: list[str] = ["task", "approval", "milestone"];

obj Findings {
    has problems: list[str] = [];

    def add(line: str);
}

def is_text(v: any) -> bool;

def is_count(v: any) -> bool;

def is_day(v: any) -> bool;

def list_at(doc: dict[str, any], key: str, where: str, f: Findings) -> list[any];

def names_at(doc: dict[str, any], key: str, where: str, f: Findings) -> list[str];

def json_text(v: any) -> str;

def check_plan(data: any) -> list[str];

def check_teams(doc: dict[str, any], people: list[str], f: Findings);

def check_items(doc: dict[str, any], people: list[str], f: Findings) -> dict[str, list[str]];

def check_item(rec: dict[str, any], people: list[str], waits: dict[str, list[str]], f: Findings);

def find_cycles(waits: dict[str, list[str]]) -> list[list[str]];
