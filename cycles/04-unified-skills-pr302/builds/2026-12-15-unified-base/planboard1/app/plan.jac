"""The plan as a graph: items, people, teams, who is on what and what waits for what; kept as JSON."""
import json;
import os;
import re;
import from datetime { date }

obj PlanError(Exception) {}

obj UsageError(Exception) {}

node Item {
    has name: str,
        done: bool = False;

    def kind -> str;

    def days -> int;
}

node Task(Item) {
    has estimate: int = 1;

    override def kind -> str;

    override def days -> int;
}

node Approval(Item) {
    override def kind -> str;

    override def days -> int;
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

node Board {
    has project: str,
        start: str,
        holidays: list[str] = [],
        dropped: list[str] = [],
        named: dict[str, Item] = {};

    def items -> list[Item];
    def people -> list[Person];
    def teams -> list[Team];
    def find_item(called: str) -> Item | None;
    def find_person(called: str) -> Person | None;
    def find_team(called: str) -> Team | None;
    def item(called: str) -> Item;
    def person(called: str) -> Person;
    def team(called: str) -> Team;
    def add_item(it: Item) -> Item;
    def add_person(called: str) -> Person;
    def add_team(called: str) -> Team;
    def lead_of(it: Item) -> Person | None;
    def helpers_of(it: Item) -> list[Person];
    def approver_of(it: Item) -> Person | None;
    def owner_of(it: Item) -> Person | None;
    def role_of(p: Person, it: Item) -> str;
    def waits_of(it: Item) -> list[WaitsFor];
    def waited_by(it: Item) -> list[WaitsFor];
    def is_done(it: Item) -> bool;
    def assign(it: Item, who: Person, role: str) -> str;
    def unassign(it: Item, who: Person) -> str;
    def set_wait(it: Item, before: Item, gap: int, reason: str) -> bool;
    def drop_wait(it: Item, before: Item) -> bool;
    def to_json -> dict[str, any];
}

edge HasItem: Board --> Item {}

edge HasPerson: Board --> Person {}

edge HasTeam: Board --> Team {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

edge MemberOf: Person --> Team {}

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

glob NAME_RE: str = "^[A-Za-z0-9][A-Za-z0-9_.-]*$";

glob MAX_DAYS: int = 10000;

def check_name(called: str, what: str);

def parse_date(text: str) -> date;

def parse_days(text: str, what: str) -> int;

def by_name(it: Item) -> str;

def sort_items(items: list[Item]) -> list[Item];

def target_of(e: WaitsFor) -> Item;

def source_of(e: WaitsFor) -> Item;

def new_board(project: str, start: str) -> Board;

def text_of(v: any, what: str) -> str;

def list_of(v: any, what: str) -> list[any];

def dict_of(v: any, what: str) -> dict[str, any];

def int_of(v: any, what: str) -> int;

def board_from_json(data: any) -> Board;

def load_board(path: str) -> Board;

def save_board(b: Board, path: str);
