"""The plan as a graph: items, people, teams, who works on what, what waits for what, and the plan file.

Every node hangs off `root`. `load_plan` reads a plan file into the graph, keeping what it cannot place as
problems for `check`; `save_plan` writes the graph back.
"""
import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

glob LEAD: str = "lead",
     HELPER: str = "helper",
     APPROVER: str = "approver",
     KINDS: list[str] = ["task", "approval", "milestone"];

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
        done: bool = False,
        estimate: int | None = None;

    def kind -> str;
    def duration -> int;
}

node Task(Item) {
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

edge Member: Team --> Person {}

edge Works: Person --> Item {
    has role: str;
}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

def new_plan(name: str, start: str) -> Project;
def project -> Project;
def clear_plan;
def load_plan(path: str) -> list[str];
def read_plan(data: any) -> list[str];
def plan_data -> dict[str, any];
def save_plan(path: str);
def json_text(v: any) -> str | None;
def json_count(v: any) -> int | None;
def json_names(v: any) -> list[str] | None;
def parse_day(text: str) -> date;
def check_name(text: str, what: str) -> str;
def make_item(kind: str, name: str, estimate: int | None) -> Item;
def find_item(called: str) -> Item | None;
def find_person(called: str) -> Person | None;
def find_team(called: str) -> Team | None;
def item(called: str) -> Item;
def person(called: str) -> Person;
def team(called: str) -> Team;
def all_items -> list[Item];
def all_people -> list[Person];
def all_teams -> list[Team];
def people_in(role: str, it: Item) -> list[Person];
def lead_of(it: Item) -> Person | None;
def owner_of(it: Item) -> Person | None;
def is_done(it: Item) -> bool;
def done_within(it: Item, memo: dict[str, bool]) -> bool;
def roles_of(p: Person) -> list[tuple[Item, str]];
def teams_of(p: Person) -> list[Team];
def members_of(t: Team) -> list[Person];
def waits_on(it: Item) -> list[Waits];
def waited_by(it: Item) -> list[Waits];
def source_of(w: Waits) -> Item;
def target_of(w: Waits) -> Item;
def assign(it: Item, who: Person, role: str | None) -> str;
def unassign(it: Item, who: Person) -> str;
def add_wait(waiter: Item, on: Item, gap: int, reason: str) -> str;
def days_text(n: int) -> str;
