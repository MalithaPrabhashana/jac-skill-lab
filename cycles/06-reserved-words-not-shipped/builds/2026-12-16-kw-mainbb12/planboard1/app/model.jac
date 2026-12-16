"""The plan as a graph: work items, people and teams, and the edges that join them."""

obj PlanError(Exception) {}

node Plan {
    has project: str,
        start: str,
        holidays: list[str] = [];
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

edge Member: Team --> Person {}

edge Works: Person --> Item {
    has role: str;
}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

glob LEAD: str = "lead";

glob HELPER: str = "helper";

glob APPROVER: str = "approver";

def items_of(plan: Plan) -> list[Item];

def people_of(plan: Plan) -> list[Person];

def teams_of(plan: Plan) -> list[Team];

def find_item(plan: Plan, called: str) -> Item | None;

def find_person(plan: Plan, called: str) -> Person | None;

def find_team(plan: Plan, called: str) -> Team | None;

def item_named(plan: Plan, called: str) -> Item;

def person_named(plan: Plan, called: str) -> Person;

def team_named(plan: Plan, called: str) -> Team;

def kind_of(i: Item) -> str;

def duration_of(i: Item) -> int;

def waits_on(i: Item) -> list[Item];

def waited_by(i: Item) -> list[Item];

def wait_link(waiter: Item, on: Item) -> WaitsFor;

def people_on(i: Item, role: str) -> list[Person];

def lead_of(i: Item) -> Person | None;

def owner_of(i: Item) -> Person | None;

def roles_of(p: Person) -> list[tuple[Item, str]];

def teams_with(p: Person) -> list[Team];

def members_of(t: Team) -> list[Person];

def is_done(i: Item) -> bool;

def by_name(things: list[Item]) -> list[Item];
