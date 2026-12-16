"""The plan file: reading plan.json into the graph, every problem found on the way, and writing it back."""

import json;
import os;
import re;
import from datetime { date }

glob NAME_RULE: str = "^[A-Za-z0-9][A-Za-z0-9_.-]*$";

def valid_name(called: str) -> bool;

def parse_date(text: str) -> date | None;

def new_plan(called: str, start: str);

def text_of(v: any) -> str | None;

def count_of(v: any) -> int | None;

def names_in(v: any, where: str, problems: list[str]) -> list[str];

def claim(called: str, what: str, taken: dict[str, str], problems: list[str]) -> bool;

def read_plan(path: str) -> list[str];

def build(data: dict[str, any]) -> list[str];

def build_holidays(proj: Project, v: any, problems: list[str]);

def build_teams(v: any, taken: dict[str, str], problems: list[str]);

def build_items(v: any, taken: dict[str, str], problems: list[str]);

def build_item(x: dict[str, any], taken: dict[str, str], problems: list[str]);

def build_waits(v: any, problems: list[str]);

def plan_data -> dict[str, any];

def save_plan(path: str);

def clear_plan;
