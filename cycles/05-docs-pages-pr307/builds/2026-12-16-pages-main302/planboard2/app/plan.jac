"""The plan as a graph under root: the project, work items, people, teams, and the JSON file the plan is kept in."""
import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

node Project {
    has name: str,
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

edge Member: Team --> Person {}

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

def clear_plan;

def project -> Project;

def items -> list[Item];

def people -> list[Person];

def teams -> list[Team];

def item_named(called: str) -> Item | None;

def person_named(called: str) -> Person | None;

def team_named(called: str) -> Team | None;

def find_item(called: str) -> Item;

def find_person(called: str) -> Person;

def find_team(called: str) -> Team;

def waits_on(it: Item) -> list[Item];

def waited_by(it: Item) -> list[Item];

def wait_link(waiter: Item, on: Item) -> WaitsFor | None;

def lead_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def approver_of(it: Item) -> Person | None;

def owner_of(it: Item) -> Person | None;

def members_of(t: Team) -> list[Person];

def teams_of(p: Person) -> list[Team];

def done_within(it: Item, memo: dict[str, bool], active: set[str]) -> bool;

def is_done(it: Item) -> bool;

def is_open(it: Item) -> bool;

def parse_day(text: str) -> date;

def new_plan(called: str, start: str);

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def check_name(called: str);

def add_item(it: Item) -> Item;

def join_team(p: Person, t: Team) -> bool;

def add_holiday(day: str) -> bool;

def as_text(v: any) -> str | None;

def as_count(v: any) -> int | None;

def as_list(v: any) -> list[any] | None;

def as_record(v: any) -> dict[str, any] | None;

def read_document(path: str) -> dict[str, any];

def parse_document(text: str, origin: str) -> dict[str, any];

def load_text(text: str) -> list[str];

def load_plan(path: str) -> list[str];

def load_document(doc: dict[str, any]) -> list[str];

def load_project(doc: dict[str, any], problems: list[str]);

def load_people(doc: dict[str, any], problems: list[str]);

def load_teams(doc: dict[str, any], problems: list[str]);

def load_items(doc: dict[str, any], problems: list[str]) -> list[tuple[Item, dict[str, any]]];

def make_item(called: str, rec: dict[str, any], problems: list[str]) -> Item | None;

def load_people_on(it: Item, rec: dict[str, any], problems: list[str]);

def load_person_ref(it: Item, role: str, v: any, problems: list[str]) -> Person | None;

def load_waits(it: Item, rec: dict[str, any], problems: list[str]);

def plan_document -> dict[str, any];

def item_document(it: Item) -> dict[str, any];

def save_plan(path: str);
