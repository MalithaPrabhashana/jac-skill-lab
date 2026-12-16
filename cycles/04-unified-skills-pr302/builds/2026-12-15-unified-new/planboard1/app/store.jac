"""The plan file: reads plan.json into the graph under root, and writes the graph back."""

import json;
import os;
import from datetime { date }

def parse_day(text: str) -> date | None;
def create_plan(path: str, name: str, start: str, replace: bool);
def load_plan(path: str) -> list[str];
def save_plan(path: str);
def read_people(doc: dict[str, any], problems: list[str]);
def read_teams(doc: dict[str, any], problems: list[str]);
def read_items(doc: dict[str, any], problems: list[str]);
def read_links(doc: dict[str, any], problems: list[str]);
def link_person(item: Item, who: any, role: str, problems: list[str]);
def list_of(value: any, what: str, problems: list[str]) -> list[any];
def text_of(value: any) -> str | None;
def int_of(value: any) -> int | None;
def claim(name: str, what: str, problems: list[str]) -> bool;
