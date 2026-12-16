"""The plan as a graph: work items, people and teams, and the edges that join them."""

import re;

obj PlanError(Exception) {}

obj UsageError(Exception) {}

node Project {
    has name: str,
        start: str,
        holidays: list[str] = [];
}

node Item {
    has name: str,
        title: str = "",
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

node Person {
    has name: str;
}

node Team {
    has name: str;
}

edge Member: Team --> Person {}

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

obj Wait {
    has other: Item,
        gap: int,
        reason: str;
}

def clear_plan;
def project -> Project;
def valid_name(name: str) -> bool;
def kind_of_name(name: str) -> str | None;
def find_item(name: str) -> Item | None;
def find_person(name: str) -> Person | None;
def find_team(name: str) -> Team | None;
def item_named(name: str) -> Item;
def person_named(name: str) -> Person;
def team_named(name: str) -> Team;
def all_items -> list[Item];
def all_people -> list[Person];
def all_teams -> list[Team];
def by_name(names: list[str]) -> list[str];
def is_done(item: Item) -> bool;
def is_open(item: Item) -> bool;
def lead_of(item: Item) -> Person | None;
def helpers_of(item: Item) -> list[Person];
def approver_of(item: Item) -> Person | None;
def people_on(item: Item) -> list[Person];
def prereqs(item: Item) -> list[Item];
def dependents(item: Item) -> list[Item];
def waits_of(item: Item) -> list[Wait];
def waited_by(item: Item) -> list[Wait];
def teams_of(person: Person) -> list[Team];
def members_of(team: Team) -> list[Person];
def days(n: int) -> str;
