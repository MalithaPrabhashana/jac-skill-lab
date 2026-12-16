"""Problems in a plan file someone edited by hand: loops, misshapen items, and names that do not exist."""
import json;

def problems(doc: dict[str, any]) -> list[str];
def names_in(doc: dict[str, any], key: str) -> list[str];
def check_top(doc: dict[str, any], found: list[str]);
def check_people_and_teams(doc: dict[str, any], found: list[str]);
def check_items(doc: dict[str, any], found: list[str]);
def check_item(raw: dict[str, any], label: str, people: list[str], found: list[str]);
def check_waits(doc: dict[str, any], found: list[str]);
def check_loops(doc: dict[str, any], found: list[str]);
def has_value(raw: dict[str, any], key: str) -> bool;
