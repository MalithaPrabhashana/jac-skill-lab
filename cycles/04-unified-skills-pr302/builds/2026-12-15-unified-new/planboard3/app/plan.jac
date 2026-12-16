"""The plan: work items, people and teams as a graph under root, read from and written to a JSON file."""

import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

obj UsageError(Exception) {}

node Project {
    has name: str,
        start: str,
        holidays: list[str] = [];
}

node Item {
    has name: str,
        done: bool = False,
        estimate: int | None = None;
}

node Task(Item) {}

node Approval(Item) {}

node Milestone(Item) {}

node Person {
    has name: str;
}

node Team {
    has name: str;
}

edge Member: Team --> Person {}

edge Role: Person --> Item {
    has role: str;
}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

glob problems: list[str] = [];

glob lossy: bool = False;

def parse_date(text: str) -> date | None;

def clear_graph;

def new_plan(name: str, start: str) -> Project;

def project -> Project;

def items -> list[Item];

def people -> list[Person];

def teams -> list[Team];

def item_named(called: str) -> Item | None;

def person_named(called: str) -> Person | None;

def team_named(called: str) -> Team | None;

def find_item(called: str) -> Item;

def find_person(called: str) -> Person;

def find_team(called: str) -> Team;

def kind_of(it: Item) -> str;

def duration(it: Item) -> int;

def waits(it: Item) -> list[WaitsFor];

def waited_by(it: Item) -> list[WaitsFor];

def prereqs(it: Item) -> list[Item];

def dependents(it: Item) -> list[Item];

def edge_source(e: WaitsFor) -> Item;

def edge_target(e: WaitsFor) -> Item;

def done_within(it: Item, visiting: set[str]) -> bool;

def is_done(it: Item) -> bool;

def roles_on(it: Item) -> list[tuple[Person, str]];

def people_in(it: Item, role: str) -> list[Person];

def lead_of(it: Item) -> Person | None;

def approver_of(it: Item) -> Person | None;

def roles_of(p: Person) -> list[tuple[Item, str]];

def teams_of(p: Person) -> list[Team];

def members_of(t: Team) -> list[Person];

def add_role(p: Person, it: Item, role: str);

def add_wait(it: Item, on: Item, gap: int, reason: str);

def as_str(v: any) -> str | None;

def as_int(v: any) -> int | None;

def as_list(v: any) -> list[any] | None;

def as_dict(v: any) -> dict[str, any] | None;

def note(text: str, loses: bool);

def names_in(v: any, what: str) -> list[str];

def load_people(doc: dict[str, any]);

def load_teams(doc: dict[str, any]);

def make_item(n: str, kind: str) -> Item | None;

def load_item(x: any) -> tuple[Item, dict[str, any]] | None;

def link_person(it: Item, who: str, role: str);

def link_item(it: Item, d: dict[str, any]);

def load_dates(doc: dict[str, any]) -> tuple[str, list[str]];

def load(path: str) -> Project;

def item_doc(it: Item) -> dict[str, any];

def save(path: str);

def noted(prefix: str) -> bool;

def structure_problems -> list[str];
