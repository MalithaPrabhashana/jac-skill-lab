"""What each command prints: plain lines a person reads, one thing a line where it is a list."""

import from datetime { date }

def days(n: int) -> str;
def status(it: Item) -> str;
def item_line(it: Item) -> str;
def list_items -> list[str];
def list_people -> list[str];
def list_teams -> list[str];
def show_item(it: Item) -> list[str];
def show_person(who: Person) -> list[str];
def show_team(group: Team) -> list[str];
def show_blocked(it: Item) -> list[str];
def show_impact(it: Item) -> list[str];
def show_ready -> list[str];
def show_unowned(it: Item) -> list[str];
def show_schedule -> list[str];
def show_what_if(name: str, more: int) -> list[str];
