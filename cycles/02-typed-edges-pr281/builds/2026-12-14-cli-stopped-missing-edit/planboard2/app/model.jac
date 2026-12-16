"""The plan as a graph: its project, people, teams, work items and waits, read from and written to JSON.

Every command loads the plan file into nodes under `root`, asks its question of the graph, and,
when it changed the plan, writes the graph back. `build_plan` reads a document that may have been
edited by hand: it keeps what is sound and returns every problem it found, as a sentence.
"""

import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

node Project {
    has name: str,
        start: str,
        holidays: list[str] = [];
}

node Person {
    has name: str;
}

node Team {
    has name: str;
}

node Item {
    has name: str,
        done: bool = False;
}

node Task(Item) {
    has estimate: int = 1;
}

node Approval(Item) {}

node Milestone(Item) {}

edge Member: Team --> Person {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

def project -> Project;

def items -> list[Item];

def people -> list[Person];

def teams -> list[Team];

def find_item(called: str) -> Item | None;

def item_named(called: str) -> Item;

def find_person(called: str) -> Person | None;

def person_named(called: str) -> Person;

def find_team(called: str) -> Team | None;

def team_named(called: str) -> Team;

def kind_of(it: Item) -> str;

def waits_of(it: Item) -> list[Item];

def waiters_of(it: Item) -> list[Item];

def wait_edge(waiter: Item, on: Item) -> Waits | None;

def lead_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def approver_of(it: Item) -> Person | None;

def owner_of(it: Item) -> Person | None;

def is_done(it: Item, seen: set[str] = set()) -> bool;

def teams_of(p: Person) -> list[Team];

def members_of(t: Team) -> list[Person];

def duration_of(it: Item) -> int;

def plain_name(text: str, what: str) -> str;

def parse_day(text: str, what: str) -> date;

def count_of(value: any) -> int | None;

def new_plan(name: str, start: str);

def build_plan(doc: dict[str, any]) -> list[str];

def plan_doc -> dict[str, any];

def load_plan(path: str) -> list[str];

def save_plan(path: str);
