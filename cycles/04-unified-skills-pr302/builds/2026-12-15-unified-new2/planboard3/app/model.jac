"""The plan as a graph under root: the project, its items, people and teams, read from and written to JSON.

Items wait for items along WaitsFor edges, from the item that waits to the item it waits for.
People lead and help tasks, approve approvals and belong to teams. Loading never refuses a plan
that parses as JSON: what cannot be put in the graph is kept as a problem for `check` to report.
"""
import json;
import os;

obj PlanError(Exception) {}

node Project {
    has name: str,
        start: str,
        holidays: list[str] = [];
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

node Person {
    has name: str;
}

node Team {
    has name: str;
}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge MemberOf: Person --> Team {}

obj Loaded {
    has project: Project,
        problems: list[str] = [];
}

def kind_of(item: Item) -> str;
def duration_of(item: Item) -> int;
def is_done(item: Item) -> bool;
def settled(item: Item, memo: dict[str, bool], visiting: set[str]) -> bool;
def is_open(item: Item) -> bool;
def lead_of(item: Item) -> Person | None;
def helpers_of(item: Item) -> list[Person];
def approver_of(item: Item) -> Person | None;
def project -> Project;
def items -> list[Item];
def people -> list[Person];
def teams -> list[Team];
def find_item(called: str) -> Item;
def find_person(called: str) -> Person;
def find_team(called: str) -> Team;
def waits_for(item: Item) -> list[WaitsFor];
def waited_by(item: Item) -> list[WaitsFor];
def wait_source(link: WaitsFor) -> Item;
def wait_target(link: WaitsFor) -> Item;
def clear_plan;
def new_project(name: str, start: str) -> Project;
def count_of(value: any) -> int | None;
def load_items(raw: list[any], problems: list[str]);
def load_waits(raw: list[any], problems: list[str]);
def load_data(raw: any) -> Loaded;
def load_file(path: str) -> Loaded;
def to_data -> dict[str, any];
def save_file(path: str);
