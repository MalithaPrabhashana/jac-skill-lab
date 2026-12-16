"""The plan file: reading plan.json into the graph, with every problem found on the way, and writing it back."""

import json;
import os;
import from datetime { date }

obj Problem {
    has text: str,
        lossy: bool = True;
}

def flag(problems: list[Problem], text: str, lossy: bool = True);

def is_date(text: any) -> bool;

def whole(v: any) -> int | None;

def names_in(v: any, what: str, problems: list[Problem]) -> list[str];

def fields_of(v: any) -> dict[str, any] | None;

def list_of(data: dict[str, any], key: str, problems: list[Problem]) -> list[any];

def read_plan_text(text: str, where: str) -> list[Problem];

def link_people(it: Item, f: dict[str, any], problems: list[Problem]);

def link_waits(it: Item, f: dict[str, any], problems: list[Problem]);

def load_plan(path: str) -> list[Problem];

def plan_data -> dict[str, any];

def save_plan(path: str);

def new_plan(project: str, start: str);
