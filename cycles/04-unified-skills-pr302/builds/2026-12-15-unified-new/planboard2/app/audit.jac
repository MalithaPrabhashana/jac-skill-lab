"""Checks a plan file as written, perhaps by hand: loops, misused kinds, unknown names and malformed entries."""
import json;
import from datetime { date }

obj Problem {
    has text: str,
        blocking: bool = False;
}

obj Audit {
    has found: list[Problem] = [],
        people: set[str] = set(),
        items: set[str] = set(),
        waits: dict[str, list[str]] = {};

    def note(text: str, blocking: bool = False);

    def is_count(value: any) -> bool;

    def names_in(value: any, what: str) -> list[str];

    def top(raw: dict[str, any]);

    def teams(raw: dict[str, any]);

    def item_entries(raw: dict[str, any]) -> list[dict[str, any]];

    def item(rec: dict[str, any]);

    def person_ref(value: any, what: str) -> str | None;

    def wait_list(called: str, value: any);

    def groups -> list[set[str]];

    def shortest_loop(start: str, within: set[str]) -> list[str];

    def loops;
}

def json_text(value: any) -> str;

def audit_plan(raw: dict[str, any]) -> list[Problem];

def blocking_problems(raw: dict[str, any]) -> list[Problem];
