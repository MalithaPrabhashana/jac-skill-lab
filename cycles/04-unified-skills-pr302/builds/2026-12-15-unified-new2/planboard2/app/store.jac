"""The plan file: JSON read into the graph under root, with every problem it holds, and written back.

Reading never refuses a file that parses as a JSON object: what cannot go in the graph becomes a
problem, and the rest is loaded, so `check` can report everything at once.
"""
import json;
import os;

def new_plan(title: str, start: str);
def load_file(path: str) -> list[str];
def load_data(raw: any) -> list[str];
def list_of(doc: dict[str, any], key: str, problems: list[str]) -> list[any];
def text_of(value: any) -> str | None;
def count_of(value: any) -> int | None;
def load_people(doc: dict[str, any], problems: list[str]);
def load_teams(doc: dict[str, any], problems: list[str]);
def load_items(doc: dict[str, any], problems: list[str]);
def load_people_on(item: Item, rec: dict[str, any], problems: list[str]);
def load_waits(doc: dict[str, any], problems: list[str]);
def present(rec: dict[str, any], key: str) -> bool;
def to_data -> dict[str, any];
def item_data(item: Item) -> dict[str, any];
def save_file(path: str);
