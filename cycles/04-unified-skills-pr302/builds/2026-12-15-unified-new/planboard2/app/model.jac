"""The plan as a graph: work items, people, teams and waits, read from and written to the plan file."""
import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

glob finished_memo: dict[str, bool] = {};

node Project {
    has name: str,
        start: str,
        holidays: list[str] = [];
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

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

edge Member: Team --> Person {}

def project -> Project;

def all_items -> list[Item];

def all_people -> list[Person];

def all_teams -> list[Team];

def find_item(called: str) -> Item;

def find_person(called: str) -> Person;

def find_team(called: str) -> Team;

def check_name(what: str, called: str);

def parse_day(text: str) -> date;

def new_project(called: str, start: str) -> Project;

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def join_team(who: Person, t: Team);

def leave_team(who: Person, t: Team);

def check_new_item(called: str);

def add_task(called: str, days: int) -> Task;

def add_approval(called: str, approver: Person) -> Approval;

def add_milestone(called: str) -> Milestone;

def add_holiday(day: str);

def is_finished(it: Item) -> bool;

def forget_finished;

def mark_done(it: Item);

def lead_of(it: Item) -> Person | None;

def approver_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def owner_of(it: Item) -> Person | None;

def item_kinds -> list[str];

def make_item(kind_name: str, called: str) -> Item;

def read_raw(path: str) -> dict[str, any];

def text_list(value: any) -> list[str];

def build(raw: dict[str, any]) -> Project;

def to_raw -> dict[str, any];

def write_raw(path: str, raw: dict[str, any]);

def clear_plan;

def assign(it: Item, who: Person, role: str);

def unassign(it: Item, who: Person);

def open_roles(who: Person) -> list[tuple[Item, str]];
