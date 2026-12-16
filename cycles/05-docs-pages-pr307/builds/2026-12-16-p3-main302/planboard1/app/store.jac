"""The plan file: reads plan.json into the graph, noting each problem a hand edit left, and writes the graph back."""

import json;
import os;
import from datetime { date }

def load_plan(path: str) -> list[str];

def build_graph(doc: dict[str, any]) -> list[str];

def text_of(v: any) -> str | None;

def count_of(v: any) -> int | None;

def list_of(doc: dict[str, any], key: str, where: str, problems: list[str]) -> list[any];

def names_in(doc: dict[str, any], key: str, where: str, problems: list[str]) -> list[str];

def read_project(doc: dict[str, any], problems: list[str]);

def read_people(doc: dict[str, any], problems: list[str]);

def read_teams(doc: dict[str, any], problems: list[str]);

obj Loaded {
    has it: Item,
        doc: dict[str, any];
}

def read_items(doc: dict[str, any], problems: list[str]) -> list[Loaded];

def has_key(rec: dict[str, any], key: str) -> bool;

def make_item(called: str, rec: dict[str, any], problems: list[str]) -> Item | None;

def link_item(rec: Loaded, problems: list[str]);

def plan_doc -> dict[str, any];

def save_plan(path: str);
