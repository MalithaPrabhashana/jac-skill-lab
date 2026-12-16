"""The plan as a graph: the project, its work items, people and teams, and the edges joining them."""
import from datetime { date }

obj PlanError(Exception) {}

enum Role {
    LEAD = "lead",
    HELPER = "helper",
    APPROVER = "approver",
}

node Project {
    has name: str,
        start: date,
        holidays: list[date] = [];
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

edge Works: Person --> Item {
    has role: Role;
}

def project -> Project;

def has_project -> bool;

def items -> list[Item];

def people -> list[Person];

def teams -> list[Team];

def find_item(called: str) -> Item;

def find_person(called: str) -> Person;

def find_team(called: str) -> Team;

def kind_of(item: Item) -> str;

def days_of(item: Item) -> int;

def is_done(item: Item) -> bool;

def done_within(item: Item, seen: set[str]) -> bool;

def status_of(item: Item) -> str;

def waits_of(item: Item) -> list[WaitsFor];

def waiters_of(item: Item) -> list[WaitsFor];

def wait_target(link: WaitsFor) -> Item;

def wait_source(link: WaitsFor) -> Item;

def staff_of(item: Item, role: Role) -> list[Person];

def lead_of(item: Item) -> Person | None;

def work_of(person: Person) -> list[Works];

def work_item(work: Works) -> Item;

def teams_of(person: Person) -> list[Team];

def members_of(team: Team) -> list[Person];

def start_plan(called: str, start: date) -> Project;

def check_new_name(called: str, what: str);

def add_person(called: str) -> Person;

def add_team(called: str) -> Team;

def add_task(called: str, estimate: int) -> Task;

def add_approval(called: str, approver: str) -> Approval;

def add_milestone(called: str) -> Milestone;

def add_holiday(day: date);

def join_team(person_name: str, team_name: str);

def mark_done(item_name: str) -> Item;

def assign(item_name: str, person_name: str, role: Role);

def unassign(item_name: str, person_name: str) -> Role;

def connect_wait(waiter: Item, target: Item, gap: int, reason: str);

def add_wait(waiter_name: str, target_name: str, gap: int, reason: str) -> bool;

def clear_plan;
