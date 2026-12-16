"""The plan: items, people and teams as a graph under root, read from and written to its JSON file."""

import json;
import os;
import difflib;
import from datetime { date }

obj PlanError(Exception) {}

node Project {
    has name: str,
        start: str,
        holidays: list[str] = [];
}

node Item {
    has name: str,
        title: str = "",
        done: bool = False;
}

node Task(Item) {
    has estimate: int = 1;
}

node Approval(Item) {
    has estimate: int | None = None;
}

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

edge Assigned: Person --> Item {
    has role: str = "lead";
}

edge MemberOf: Person --> Team {}

obj Loaded {
    has broken: list[str] = [],
        rules: list[str] = [];
}

def kind_of(it: Item) -> str;

def project -> Project;

def all_items -> list[Item];

def all_people -> list[Person];

def all_teams -> list[Team];

def find_item(called: str) -> Item | None;

def find_person(called: str) -> Person | None;

def find_team(called: str) -> Team | None;

def item_named(called: str) -> Item;

def person_named(called: str) -> Person;

def team_named(called: str) -> Team;

def nearby(called: str, names: list[str]) -> str;

def check_name(called: str, what: str);

def parse_date(text: str) -> date;

def is_done(it: Item) -> bool;

def done_within(it: Item, seen: set[str]) -> bool;

def people_on(it: Item, role: str) -> list[Person];

def lead_of(it: Item) -> Person | None;

def owner_of(it: Item) -> Person | None;

def waits_on(it: Item) -> list[WaitsFor];

def waited_by(it: Item) -> list[WaitsFor];

def teams_of(p: Person) -> list[Team];

def members_of(t: Team) -> list[Person];

def roles_of(p: Person) -> list[Assigned];

def clear_plan;

def start_plan(name: str, start: str);

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def join_team(who: str, team: str) -> bool;

def add_task(called: str, estimate: int, title: str = "") -> Task;

def add_approval(called: str, approver: str, title: str = "") -> Approval;

def add_milestone(called: str, title: str = "") -> Milestone;

def add_holiday(day: str) -> bool;

def mark_done(called: str) -> bool;

def assign(called: str, who: str, role: str) -> str;

def unassign(called: str, who: str);

def add_wait(called: str, on: str, gap: int = 0, reason: str = "") -> bool;

def remove_wait(called: str, on: str);

def load_plan(path: str) -> Loaded;

def read_plan(path: str);

def plan_to_data -> dict[str, any];

def save_plan(path: str);
