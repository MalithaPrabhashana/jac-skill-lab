"""The plan file: reads plan.json into the graph, noting every problem it finds, and writes it back."""

import json;
import os;
import re;
import from datetime { date }

obj Loaded {
    has plan: Plan,
        problems: list[str] = [];
}

glob NAME_PATTERN: str = r"^[A-Za-z0-9][A-Za-z0-9_.-]*$";

def is_good_name(text: str) -> bool;

def parse_day(text: str) -> date | None;

def fresh_plan(project: str, start: str) -> Plan;

def text_field(rec: dict[str, any], key: str, where: str, problems: list[str]) -> str | None;

def records(doc: dict[str, any], key: str, problems: list[str]) -> list[dict[str, any]];

def name_list(rec: dict[str, any], key: str, where: str, problems: list[str]) -> list[str];

def int_field(rec: dict[str, any], key: str, where: str, problems: list[str]) -> int | None;

def bool_field(rec: dict[str, any], key: str, where: str, problems: list[str]) -> bool;

def build_plan(doc: dict[str, any]) -> Loaded;

def load_people(loaded: Loaded, doc: dict[str, any]);

def load_teams(loaded: Loaded, doc: dict[str, any]);

def load_items(loaded: Loaded, doc: dict[str, any]);

def load_waits(loaded: Loaded, doc: dict[str, any]);

def read_plan(path: str) -> Loaded;

def plan_doc(plan: Plan) -> dict[str, any];

def write_plan(plan: Plan, path: str);
