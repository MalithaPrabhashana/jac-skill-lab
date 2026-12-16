"""The plan as a graph of items, people and teams, read from and written to its JSON file.

A `Plan` node hangs off `root`; every item, person and team hangs off the plan. An item waits for
another through a `Waits` edge, people lead, help with or approve items through `Leads`, `Helps`
and `Approves` edges, and a team holds its people through `Member` edges. Loading a file someone
edited by hand never fails on what is inside it: what cannot be placed in the graph is recorded
in `Plan.problems`, which `planboard check` prints."""
import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

obj UsageError(Exception) {}

node Item {
    has name: str;

    def kind -> str;
    def duration -> int;
}

node Task(Item) {
    has estimate: int,
        done: bool = False;

    override def kind -> str;
    override def duration -> int;
}

node Approval(Item) {
    has done: bool = False;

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

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge Member: Team --> Person {}

node Plan {
    has project: str,
        start: date,
        path: str = "",
        holidays: list[date] = [],
        problems: list[str] = [];

    def items -> list[Item];
    def people -> list[Person];
    def teams -> list[Team];
    def find_item(called: str) -> Item | None;
    def find_person(called: str) -> Person | None;
    def find_team(called: str) -> Team | None;
    def item(called: str) -> Item;
    def person(called: str) -> Person;
    def team(called: str) -> Team;
    def add_task(called: str, estimate: int) -> Task;
    def add_approval(called: str, approver: Person | None) -> Approval;
    def add_milestone(called: str) -> Milestone;
    def add_person(called: str) -> Person;
    def add_team(called: str) -> Team;
    def add_holiday(day: date);
    def join(who: Person, into: Team);
    def mark_done(it: Item) -> bool;
    def assign(it: Item, who: Person, role: str);
    def unassign(it: Item, who: Person);
    def add_wait(waiter: Item, on: Item, gap: int, reason: str);
    def remove_wait(waiter: Item, on: Item);
    def to_json -> dict[str, any];
}

def new_plan(project: str, start: date, path: str) -> Plan;

def load_plan(path: str) -> Plan;

def read_plan(raw: any, path: str) -> Plan;

def save_plan(plan: Plan);

def parse_date(text: str) -> date | None;

def is_done(it: Item) -> bool;

def done_given(it: Item, memo: dict[str, bool]) -> bool;

def lead_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def approver_of(it: Item) -> Person | None;

def waits_for(it: Item) -> list[Item];

def waited_on_by(it: Item) -> list[Item];

def wait_edge(waiter: Item, on: Item) -> Waits | None;

def teams_of(who: Person) -> list[Team];

def members_of(group: Team) -> list[Person];

def role_on(who: Person, it: Item) -> str;

def by_name(items: list[Item]) -> list[Item];

def article(word: str) -> str;
