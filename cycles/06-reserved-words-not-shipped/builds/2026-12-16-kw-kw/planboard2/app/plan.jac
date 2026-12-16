"""The plan as a graph of people, teams and work items under root, and the JSON file it is kept in.

Loading never fails on a plan that was edited by hand: what does not fit is left out of the graph
and named in the loaded plan's problems, which `check` reports and every change refuses to run on.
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

obj Loaded {
    has path: str,
        project: Project,
        problems: list[str] = [];
}

def parse_date(text: str) -> date;

def parse_text(text: str, path: str) -> Loaded;

def load_plan(path: str) -> Loaded;

def new_plan(name: str, start: str, path: str) -> Loaded;

def plan_data(project: Project) -> dict[str, any];

def save_plan(loaded: Loaded);

def require_sound(loaded: Loaded);

def clear_graph;

def items -> list[Item];

def people -> list[Person];

def teams -> list[Team];

def find_item(called: str) -> Item;

def find_person(called: str) -> Person;

def find_team(called: str) -> Team;

def kind_of(i: Item) -> str;

def is_done(i: Item) -> bool;

def done_memo(i: Item, memo: dict[str, bool]) -> bool;

def whole_number(v: any) -> bool;

def lead_of(i: Item) -> Person | None;

def helpers_of(i: Item) -> list[Person];

def approver_of(i: Item) -> Person | None;

def owner_of(i: Item) -> Person | None;

def waits_of(i: Item) -> list[Waits];

def waiters_of(i: Item) -> list[Waits];

def wait_target(w: Waits) -> Item;

def wait_source(w: Waits) -> Item;

def members_of(t: Team) -> list[Person];

def teams_of(p: Person) -> list[Team];

def check_name(kind: str, called: str);

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def join_team(who: str, team_name: str);

def add_task(called: str, estimate: int) -> Task;

def add_approval(called: str, approver: str) -> Approval;

def add_milestone(called: str) -> Milestone;

def add_holiday(project: Project, day: str);

def set_done(called: str, finished: bool) -> Item;

def assign(who: str, item_name: str, role: str);

def unassign(who: str, item_name: str);
