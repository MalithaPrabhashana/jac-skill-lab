"""The plan as a graph: work items, people and teams, who is on what and what waits for what, kept in a JSON file."""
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
    def duration -> int;
}

node Task(Item) {
    has estimate: int = 1;

    override def kind -> str;
    override def duration -> int;
}

node Approval(Item) {
    override def kind -> str;
    override def duration -> int;
}

node Milestone(Item) {
    override def kind -> str;
    override def duration -> int;
}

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

edge Member: Person --> Team {}

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Approval {}

def parse_date(text: str) -> date;
def clear_plan;
def text_of(v: any) -> str;
def int_of(v: any, fallback: int) -> int;
def list_of(v: any) -> list[any];
def names_of(v: any) -> list[str];
def new_plan(project: str, start: str) -> Plan;
def read_plan_file(path: str) -> dict[str, any];
def build_plan(data: dict[str, any]) -> Plan;
def load_plan(path: str) -> Plan;
def plan_data(plan: Plan) -> dict[str, any];
def save_plan(plan: Plan, path: str);
def all_items -> list[Item];
def all_people -> list[Person];
def all_teams -> list[Team];
def find_item(called: str) -> Item | None;
def find_person(called: str) -> Person | None;
def find_team(called: str) -> Team | None;
def item_named(called: str) -> Item;
def person_named(called: str) -> Person;
def team_named(called: str) -> Team;
def lead_of(it: Item) -> Person | None;
def helpers_of(it: Item) -> list[Person];
def approver_of(it: Item) -> Person | None;
def owner_of(it: Item) -> Person | None;
def is_done(it: Item) -> bool;
def done_within(it: Item, path: set[str], memo: dict[str, bool]) -> bool;
def is_open(it: Item) -> bool;
def waits_of(it: Item) -> list[tuple[Item, WaitsFor]];
def waiters_of(it: Item) -> list[tuple[Item, WaitsFor]];
def add_person(called: str) -> Person;
def add_team(called: str) -> Team;
def join_team(who: Person, team: Team) -> bool;
def check_new_item(called: str);
def add_task(called: str, days: int) -> Task;
def add_approval(called: str, approver: Person) -> Approval;
def add_milestone(called: str) -> Milestone;
def mark_done(it: Item) -> bool;
def assign(it: Item, who: Person, role: str) -> str;
def add_wait(waiter: Item, on: Item, gap: int, reason: str) -> WaitsFor;
def add_holiday(plan: Plan, day: str) -> bool;
