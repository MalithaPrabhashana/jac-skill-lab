"""The plan: items, people and teams as a graph, read from and written to its JSON file."""
import json;
import os;
import from datetime { date }

obj PlanError(Exception) {}

obj UsageError(Exception) {}

node Item {
    has name: str,
        done: bool = False,
        estimate: int | None = None;

    def kind -> str;

    def days -> int;
}

node Task(Item) {
    override def kind -> str;

    override def days -> int;
}

node Approval(Item) {
    override def kind -> str;

    override def days -> int;
}

node Milestone(Item) {
    override def kind -> str;

    override def days -> int;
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

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

edge Member: Team --> Person {}

obj Plan {
    has path: str,
        project: str = "",
        start: date | None = None,
        holidays: list[date] = [],
        items: dict[str, Item] = {},
        people: dict[str, Person] = {},
        teams: dict[str, Team] = {},
        problems: list[str] = [];

    def item(name: str) -> Item;

    def person(name: str) -> Person;

    def team(name: str) -> Team;

    def what_is(name: str) -> str;

    def lead_of(it: Item) -> Person | None;

    def helpers_of(it: Item) -> list[Person];

    def approver_of(it: Item) -> Person | None;

    def owner_of(it: Item) -> Person | None;

    def teams_of(who: Person) -> list[Team];

    def members_of(group: Team) -> list[Person];

    def done_states -> dict[str, bool];

    def settle(it: Item, state: dict[str, bool], visiting: set[str]) -> bool;

    def check_new_name(name: str);

    def add_person(name: str) -> Person;

    def add_team(name: str) -> Team;

    def add_task(name: str, estimate: int) -> Task;

    def add_approval(name: str, approver: str) -> Approval;

    def add_milestone(name: str) -> Milestone;

    def join(person_name: str, team_name: str) -> bool;

    def leave(person_name: str, team_name: str) -> bool;

    def assign(item_name: str, person_name: str, role: str) -> str;

    def unassign(item_name: str, person_name: str) -> bool;

    def wait_edge(it: Item, before: Item) -> WaitsFor | None;

    def add_wait(item_name: str, before_name: str, gap: int, reason: str) -> bool;

    def unwait(item_name: str, before_name: str) -> bool;

    def mark_done(item_name: str, done: bool);

    def set_estimate(item_name: str, estimate: int);

    def add_holiday(day: date) -> bool;

    def shape_problems -> list[str];

    def to_data -> dict[str, any];
}

def article(word: str) -> str;

def parse_date(text: str) -> date;

def new_plan(path: str, project: str, start: date) -> Plan;

def save_plan(plan: Plan);

def read_json(path: str) -> any;

def load_plan(path: str) -> Plan;

obj Loader {
    has plan: Plan;

    def problem(text: str);

    def text_field(data: any, key: str, where: str) -> str | None;

    def names_field(data: any, key: str, where: str) -> list[str];

    def whole_field(data: any, key: str, where: str) -> int | None;

    def unknown_keys(data: any, known: list[str], where: str);

    def objects(data: any, key: str) -> list[any];

    def claim(name: str | None, where: str) -> bool;

    def find_person(name: str, where: str) -> Person | None;

    def load(data: any);

    def load_item(raw: any, where: str);

    def load_wait(raw: any, where: str);
}
