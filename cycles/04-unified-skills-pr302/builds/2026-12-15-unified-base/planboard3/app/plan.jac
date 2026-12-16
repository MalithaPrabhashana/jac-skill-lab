"""The plan as a graph: its project, work items, people and teams, read from and written to JSON."""
import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

obj Problem {
    has text: str,
        fatal: bool = False;
}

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

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

edge Member: Team --> Person {}

def is_date(text: str) -> bool;

def is_count(value: any, least: int) -> bool;

def kind_of(it: Item) -> str;

def reset;

def project -> Project;

def items -> list[Item];

def people -> list[Person];

def teams -> list[Team];

def find_item(called: str) -> Item | None;

def find_person(called: str) -> Person | None;

def find_team(called: str) -> Team | None;

def item(called: str) -> Item;

def person(called: str) -> Person;

def team(called: str) -> Team;

def waits_of(it: Item) -> list[WaitsFor];

def waiters_of(it: Item) -> list[WaitsFor];

def wait_target(e: WaitsFor) -> Item;

def wait_source(e: WaitsFor) -> Item;

def lead_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def approvers_of(it: Item) -> list[Person];

def owner_of(it: Item) -> Person | None;

def members_of(t: Team) -> list[Person];

def teams_of(p: Person) -> list[Team];

def done_map -> dict[str, bool];

def new_plan(name: str, start: str);

def names_text(names: list[str]) -> str;

def loop_text(loop: list[str]) -> str;

def wait_graph -> dict[str, list[str]];

def reach_from(start: str, graph_of: dict[str, list[str]]) -> dict[str, str];

def loops_in(graph_of: dict[str, list[str]]) -> list[list[str]];

def wait_loops -> list[list[str]];

def rule_problems -> list[Problem];

def entry_name(value: any) -> str | None;

def load_project(doc: dict[str, any], problems: list[Problem]);

def load_people(doc: dict[str, any], problems: list[Problem]);

def load_teams(doc: dict[str, any], problems: list[Problem]);

def load_item(raw: any, problems: list[Problem]) -> Item | None;

def load_people_on(it: Item, raw: dict[str, any], problems: list[Problem]);

def load_waits(it: Item, raw: dict[str, any], problems: list[Problem]);

def load_text(text: str) -> list[Problem];

def read_text(path: str) -> str;

def open_plan(path: str);

def plan_doc -> dict[str, any];

def save_plan(path: str);

def check_new_name(called: str, what: str);

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def join_team(who: str, called: str) -> bool;

def leave_team(who: str, called: str) -> bool;

def add_item(kind: str, called: str, estimate: int | None, approver: str | None) -> Item;

def add_holiday(day: str) -> bool;

def set_done(called: str, finished: bool) -> Item;

def assign(called: str, who: str, role: str) -> str;

def unassign(called: str, who: str) -> bool;

def loop_through(waiter: str, on: str) -> list[str] | None;

def add_wait(waiter: str, on: str, gap: int | None, reason: str | None) -> WaitsFor;

def remove_wait(waiter: str, on: str) -> bool;
