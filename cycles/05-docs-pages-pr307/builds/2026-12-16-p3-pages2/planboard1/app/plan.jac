"""The plan as a graph: items, people, teams, who is on what, what waits for what, and the JSON file it is kept in."""
import json;
import os;
import from datetime { date }

glob MOST_DAYS: int = 10000;

obj PlanError(Exception) {}

node Plan {
    has project: str,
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

edge HasItem: Plan --> Item {}

edge HasPerson: Plan --> Person {}

edge HasTeam: Plan --> Team {}

edge Member: Team --> Person {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

def parse_date(text: str) -> date;

def check_name(name: str, what: str);

def new_plan(project: str, start: str) -> Plan;

def kind_of(i: Item) -> str;

def duration(i: Item) -> int;

def items_of(plan: Plan) -> list[Item];

def people_of(plan: Plan) -> list[Person];

def teams_of(plan: Plan) -> list[Team];

def find_item(plan: Plan, called: str) -> Item;

def find_person(plan: Plan, called: str) -> Person;

def find_team(plan: Plan, called: str) -> Team;

def has_item(plan: Plan, called: str) -> bool;

def add_person(plan: Plan, called: str) -> Person;

def add_team(plan: Plan, called: str) -> Team;

def join_team(plan: Plan, who: str, team_name: str);

def add_holiday(plan: Plan, day: str);

def add_item(plan: Plan, item: Item) -> Item;

def add_task(plan: Plan, name: str, estimate: int) -> Task;

def add_approval(plan: Plan, name: str, approver: str) -> Approval;

def add_milestone(plan: Plan, name: str) -> Milestone;

def mark_done(plan: Plan, name: str) -> Item;

def prereqs(i: Item) -> list[Item];

def dependents(i: Item) -> list[Item];

def done_within(i: Item, seen: set[str]) -> bool;

def is_done(i: Item) -> bool;

def lead_of(i: Item) -> Person | None;

def helpers_of(i: Item) -> list[Person];

def raw_str(d: dict[str, any], key: str, fallback: str) -> str;

def raw_int(d: dict[str, any], key: str, fallback: int) -> int;

def raw_list(d: dict[str, any], key: str) -> list[any];

def raw_names(d: dict[str, any], key: str) -> list[str];

def read_raw(path: str) -> dict[str, any];

def build_plan(raw: dict[str, any]) -> Plan;

def plan_to_raw(plan: Plan) -> dict[str, any];

def save_plan(plan: Plan, path: str);

def assign(plan: Plan, item_name: str, who: str, role: str) -> Item;

def unassign(plan: Plan, item_name: str, who: str);

def add_wait(plan: Plan, waiter: str, on: str, gap: int, reason: str) -> Item;
