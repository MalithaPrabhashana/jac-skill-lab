"""The plan as a graph of items, people and teams under root, and the JSON file it is kept in."""
import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

node Plan {
    has project: str,
        start: str,
        holidays: list[str] = [];
}

node Item {
    has name: str,
        done: bool = False;

    def kind -> str;

    def length -> int;
}

node Task(Item) {
    has estimate: int = 1;

    override def kind -> str;

    override def length -> int;
}

node Approval(Item) {
    override def kind -> str;

    override def length -> int;
}

node Milestone(Item) {
    override def kind -> str;
}

node Person {
    has name: str;
}

node Team {
    has name: str;
}

edge Member: Team --> Person {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

glob KINDS: list[str] = ["task", "approval", "milestone"];

def parse_date(text: str) -> date | None;

def plan_node -> Plan;

def all_items -> list[Item];

def all_people -> list[Person];

def all_teams -> list[Team];

def get_item(called: str) -> Item | None;

def get_person(called: str) -> Person | None;

def get_team(called: str) -> Team | None;

def find_item(called: str) -> Item;

def find_person(called: str) -> Person;

def find_team(called: str) -> Team;

def name_taken(called: str) -> bool;

def check_new_name(called: str);

def lead_of(t: Task) -> Person | None;

def helpers_of(t: Task) -> list[Person];

def approver_of(a: Approval) -> Person | None;

def members_of(t: Team) -> list[Person];

def teams_of(p: Person) -> list[Team];

def new_plan(project: str, start: str);

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def join_team(who: Person, team: Team);

def leave_team(who: Person, team: Team);

def add_task(called: str, estimate: int) -> Task;

def add_approval(called: str, approver: Person) -> Approval;

def add_milestone(called: str) -> Milestone;

def is_done(i: Item) -> bool;

def milestone_done(m: Milestone, known: dict[str, bool]) -> bool;

def mark_done(item: Item, finished: bool);

def read_raw(path: str) -> dict[str, any];

def is_name(v: any) -> bool;

def is_count(v: any) -> bool;

def name_list(v: any) -> list[str];

def problems(raw: dict[str, any]) -> list[str];

def build(raw: dict[str, any]);

def load(path: str);

def to_raw -> dict[str, any];

def save(path: str);
