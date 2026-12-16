"""The plan as a graph under root: items, people, teams and waits, read from and written to its JSON file."""
import json;
import os;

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
    has estimate: int = 0;
}

node Approval(Item) {}

node Milestone(Item) {}

edge Member: Team --> Person {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

def clear_plan;

def new_plan(called: str, start: str) -> Project;

def read_raw(path: str) -> any;

def text_of(v: any) -> str;

def int_of(v: any) -> int;

def texts_of(v: any) -> list[str];

def records_of(v: any) -> list[dict[str, any]];

def build_plan(data: any) -> Project;

def plan_data -> dict[str, any];

def write_plan(path: str);

def the_project -> Project;

def all_items -> list[Item];

def all_people -> list[Person];

def all_teams -> list[Team];

def item_named(called: str) -> Item;

def person_named(called: str) -> Person;

def team_named(called: str) -> Team;

def kind_of(it: Item) -> str;

def duration_of(it: Item) -> int;

def by_name(xs: list[Person]) -> list[Person];

def lead_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def approver_of(it: Item) -> Person | None;

def owner_of(it: Item) -> Person | None;

def teams_of(p: Person) -> list[Team];

def members_of(t: Team) -> list[Person];

def waits_of(it: Item) -> list[tuple[Item, WaitsFor]];

def waiters_of(it: Item) -> list[tuple[Item, WaitsFor]];

def done_within(it: Item, seen: set[str]) -> bool;

def is_done(it: Item) -> bool;

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def join_team(p: Person, t: Team) -> bool;

def ensure_new_item(called: str);

def add_task(called: str, days: int) -> Task;

def add_approval(called: str, approver: Person) -> Approval;

def add_milestone(called: str) -> Milestone;

def mark_done(it: Item);

def assign(it: Item, p: Person, as_lead: bool);

def article(word: str) -> str;

def add_wait(it: Item, on: Item, gap: int, reason: str);

def add_holiday(day: str) -> bool;
