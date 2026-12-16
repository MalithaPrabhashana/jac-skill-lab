import json;
import os;
import from datetime { date }

glob ALLOWED: dict[str, list[str]] = {
    "plan": ["project", "start", "holidays", "teams", "people", "items"],
    "person": ["name", "teams"],
    "task": ["name", "kind", "estimate", "done", "lead", "helpers", "waits_for"],
    "approval": ["name", "kind", "approver", "done", "waits_for"],
    "milestone": ["name", "kind", "waits_for"],
    "wait": ["item", "gap", "reason"],
};

glob HOLDS: dict[str, str] = {
    "plan": "a plan has only",
    "person": "a person has only",
    "task": "a task has only",
    "approval": "an approval always takes 1 day and has one approver; it has only",
    "milestone": "a milestone takes no time, has nobody on it and is never marked done; it has only",
    "wait": "a wait has only",
};

obj Reader {
    has plan: Plan = Plan(project="", start=date(2000, 1, 3)),
        problems: list[str] = [],
        people: dict[str, Person] = {},
        teams: dict[str, Team] = {},
        items: dict[str, Item] = {},
        unknown: set[str] = set(),
        waiting: list[tuple[Item, dict[str, any]]] = [];

    def complain(problem: str);

    def read(text: str);

    def read_person(row: dict[str, any]);

    def read_item(row: dict[str, any]);

    def make_item(row: dict[str, any], called: str) -> Item | None;

    def read_people(task: Task, row: dict[str, any], whose: str);

    def read_waits(item: Item, row: dict[str, any]);

    def read_wait(item: Item, row: dict[str, any], whose: str);

    def person_in(row: dict[str, any], key: str, whose: str) -> Person | None;

    def whole_in(row: dict[str, any], key: str, least: int, whose: str) -> int;

    def known(row: dict[str, any], kind: str, whose: str);

    def is_name(value: any) -> bool;

    def name_in(row: dict[str, any], key: str, whose: str) -> str;

    def list_in(row: dict[str, any], key: str, whose: str) -> list[any];

    def names_in(row: dict[str, any], key: str, whose: str) -> list[str];

    def rows_in(row: dict[str, any], key: str, whose: str) -> list[dict[str, any]];

    def date_of(value: any, whose: str) -> date | None;
}

def read_plan(path: str) -> Reader;

def load_plan(path: str) -> Plan;

def row_of(item: Item) -> dict[str, any];

def save_plan(plan: Plan, path: str);

def row_of_wait(wait_edge: Waits) -> dict[str, any];

def problems_in(path: str) -> list[str];
