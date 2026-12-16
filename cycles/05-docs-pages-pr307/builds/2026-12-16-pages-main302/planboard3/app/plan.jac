"""The plan as a graph: the project, its work items, the people and teams, who is on what and what waits for what."""

import re;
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
        title: str = "",
        done: bool = False;

    def kind -> str abst;
    def duration -> int abst;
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

edge Member: Team --> Person {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

obj Link {
    has other: Item,
        gap: int,
        reason: str;
}

obj Role {
    has item: Item,
        role: str;
}

def as_date(text: str) -> date;
def check_name(name: str, what: str);
def project -> Project;
def start_plan(name: str, start: date) -> Project;
def items -> list[Item];
def people -> list[Person];
def teams -> list[Team];
def find_item(called: str) -> Item | None;
def item(called: str) -> Item;
def person(called: str) -> Person;
def team(called: str) -> Team;
def add_person(called: str) -> Person;
def add_team(called: str) -> Team;
def join(who: Person, group: Team);
def add_task(name: str, days: int, title: str = "") -> Task;
def add_approval(name: str, approver: Person, title: str = "") -> Approval;
def add_milestone(name: str, title: str = "") -> Milestone;
def add_holiday(day: date);
def mark_done(it: Item);
def assign(it: Item, who: Person, role: str);
def link_wait(it: Item, before: Item, gap: int = 0, reason: str = "");
def waits_for(it: Item) -> list[Link];
def waited_by(it: Item) -> list[Link];
def lead_of(it: Item) -> Person | None;
def approver_of(it: Item) -> Person | None;
def owner_of(it: Item) -> Person | None;
def helpers_of(it: Item) -> list[Person];
def teams_of(who: Person) -> list[Team];
def members(group: Team) -> list[Person];
def roles_of(who: Person) -> list[Role];
