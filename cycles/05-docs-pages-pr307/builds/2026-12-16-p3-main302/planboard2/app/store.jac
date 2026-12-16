"""Reading the plan file into the graph under root, finding things in it, and writing it back."""
import json;
import os;
import from datetime { date }

def valid_date(text: any) -> bool;
def clear_plan;
def load(path: str) -> list[str];
def save(path: str);
def start_plan(path: str, project: str, start: str);
def the_plan -> Plan;
def all_items -> list[Item];
def all_people -> list[Person];
def all_teams -> list[Team];
def find_item(called: str) -> Item | None;
def find_person(called: str) -> Person | None;
def find_team(called: str) -> Team | None;
def item_named(called: str) -> Item;
def person_named(called: str) -> Person;
def team_named(called: str) -> Team;
def lead_of(i: Item) -> Person | None;
def helpers_of(i: Item) -> list[Person];
def approver_of(i: Item) -> Person | None;
def people_on(i: Item) -> list[tuple[Person, str]];
def is_done(i: Item) -> bool;
def done_within(i: Item, open_path: set[str]) -> bool;
def is_open(i: Item) -> bool;
def item_dict(i: Item) -> dict[str, any];
