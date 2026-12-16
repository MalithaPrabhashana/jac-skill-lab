"""Reading and writing the plan file, and every problem found while reading it."""
import json;
import os;
import from datetime { date }

obj Loaded {
    has plan: Plan,
        problems: list[str] = [];
}

def parse_day(text: str) -> date;

def is_day(text: any) -> bool;

def whole(value: any) -> int | None;

def new_plan(project: str, start: str) -> Plan;

def read_plan(path: str) -> Loaded;

def plan_from(data: any) -> Loaded;

def read_people(plan: Plan, data: dict[str, any], problems: list[str]);

def read_teams(plan: Plan, data: dict[str, any], problems: list[str]);

def read_items(plan: Plan, data: dict[str, any], problems: list[str]);

def read_item(plan: Plan, spec: dict[str, any], problems: list[str]) -> Item | None;

def read_people_on(plan: Plan, i: Item, spec: dict[str, any], problems: list[str]);

def read_waits(plan: Plan, i: Item, spec: dict[str, any], problems: list[str]);

def plan_data(plan: Plan) -> dict[str, any];

def write_plan(plan: Plan, path: str);
