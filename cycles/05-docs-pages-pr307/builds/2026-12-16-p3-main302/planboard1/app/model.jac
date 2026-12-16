"""The plan as a graph under root: the project, its items, people and teams, and who and what each is joined to."""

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
        done: bool = False;
}

node Task(Item) {
    has estimate: int = 1;
}

node Approval(Item) {}

node Milestone(Item) {}

edge MemberOf: Person --> Team {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

obj Wait {
    has other: Item,
        gap: int,
        reason: str;
}

def parse_day(text: str) -> date;

def check_name(called: str);

def project -> Project;

def items -> list[Item];

def people -> list[Person];

def teams -> list[Team];

def item_named(called: str) -> Item | None;

def find_item(called: str) -> Item;

def person_named(called: str) -> Person | None;

def find_person(called: str) -> Person;

def team_named(called: str) -> Team | None;

def find_team(called: str) -> Team;

def kind_of(it: Item) -> str;

def duration(it: Item) -> int;

def is_done(it: Item) -> bool;

def done_in(it: Item, memo: dict[str, bool]) -> bool;

def waits_of(it: Item) -> list[Wait];

def waited_on_by(it: Item) -> list[Wait];

def lead_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def approver_of(it: Item) -> Person | None;

def teams_of(who: Person) -> list[Team];

def members_of(t: Team) -> list[Person];

def roles_of(who: Person) -> list[tuple[Item, str]];

def new_project(called: str, start: str) -> Project;

def add_holiday(day: str);

def remove_holiday(day: str);

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def free_item_name(called: str);

def add_task(called: str, estimate: int) -> Task;

def add_approval(called: str, approver: str) -> Approval;

def add_milestone(called: str) -> Milestone;

def set_estimate(it: Item, estimate: int);

def join_team(who: Person, t: Team);

def leave_team(who: Person, t: Team);

def assign(who: Person, it: Item, role: str);

def unassign(who: Person, it: Item);

def mark_done(it: Item);

def reopen(it: Item);

def add_wait(it: Item, prereq: Item, gap: int, reason: str);

def remove_wait(it: Item, prereq: Item);

def article(word: str) -> str;

def clear_plan;
