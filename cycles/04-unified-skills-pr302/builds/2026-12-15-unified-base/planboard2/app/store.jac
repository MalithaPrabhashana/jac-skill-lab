"""Reads plan.json into the graph, noting every problem it finds, and writes the graph back."""

import json;
import os;
import from datetime { date }

obj Loaded {
    has plan: Plan,
        problems: list[str] = [];
}

def is_date(text: str) -> bool;

def read_plan(path: str) -> Loaded;

def text_field(rec: dict[str, any], key: str, where: str, problems: list[str]) -> str;

def name_list(value: any, where: str, problems: list[str]) -> list[str];

def records(data: dict[str, any], key: str, problems: list[str]) -> list[dict[str, any]];

def whole_days(value: any) -> int | None;

def plan_from_json(data: any) -> Loaded;

def load_holidays(plan: Plan, doc: dict[str, any], problems: list[str]);

def load_people(plan: Plan, doc: dict[str, any], problems: list[str]);

def load_teams(plan: Plan, doc: dict[str, any], problems: list[str]);

def load_items(plan: Plan, doc: dict[str, any], problems: list[str]);

def load_task(plan: Plan, rec: dict[str, any], called: str, done: bool, problems: list[str]);

def load_approval(plan: Plan, rec: dict[str, any], called: str, done: bool, problems: list[str]);

def load_milestone(plan: Plan, rec: dict[str, any], called: str, problems: list[str]);

def load_waits(plan: Plan, doc: dict[str, any], problems: list[str]);

def plan_to_json(plan: Plan) -> dict[str, any];

def write_plan(plan: Plan, path: str);
