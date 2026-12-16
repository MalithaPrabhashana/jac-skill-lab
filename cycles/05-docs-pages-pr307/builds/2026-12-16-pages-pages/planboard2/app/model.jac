"""The plan as a graph: items, people and teams, who works on what, what waits for what; read from and written to JSON."""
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

edge Holds: Project --> Item | Person | Team {}

edge Member: Team --> Person {}

edge Works: Person --> Item {
    has role: str;
}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

def is_date(text: str) -> bool;

obj Plan {
    has proj: Project,
        path: str = "plan.json",
        problems: list[str] = [];

    static def fresh(name: str, start: str, path: str) -> Plan;

    static def read(path: str) -> Plan;

    static def from_data(data: dict[str, any]) -> Plan;

    def to_data -> dict[str, any];

    def save;

    def strict -> Plan;

    def has_node(among: list[any], one: any) -> bool;

    def items -> list[Item];

    def people -> list[Person];

    def teams -> list[Team];

    def item(called: str) -> Item | None;

    def person(called: str) -> Person | None;

    def team(called: str) -> Team | None;

    def need_item(called: str) -> Item;

    def need_person(called: str) -> Person;

    def need_team(called: str) -> Team;

    def members(t: Team) -> list[Person];

    def teams_of(p: Person) -> list[Team];

    def lead(it: Item) -> Person | None;

    def helpers(it: Item) -> list[Person];

    def role_of(p: Person, it: Item) -> str | None;

    def work_of(p: Person) -> list[Item];

    def target(e: Waits) -> Item;

    def source(e: Waits) -> Item;

    def prereqs(it: Item) -> list[Item];

    def dependents(it: Item) -> list[Item];

    def is_done(it: Item) -> bool;

    def done_guarded(it: Item, seen: set[str]) -> bool;

    def add_item(it: Item) -> Item;

    def add_person(called: str) -> Person;

    def add_team(called: str) -> Team;

    def join(p: Person, t: Team);

    def assign(p: Person, it: Item, role: str);

    def unassign(p: Person, it: Item);

    def mark_done(it: Item);

    def add_wait(it: Item, before: Item, gap: int, reason: str) -> Waits;

    def remove_wait(it: Item, before: Item);
}

def as_list(value: any, what: str, problems: list[str]) -> list[any];
