"""The plan as a graph: work items, people and teams, and the edges that join them.

Items wait for items along WaitsFor edges, pointing from the item that waits to the one it
waits for. People lead or help tasks, approve approvals, and are members of teams.
"""

obj PlanError(Exception) {}

node Plan {
    has project: str,
        start: str,
        holidays: list[str] = [];
}

node Item {
    has name: str,
        title: str = "",
        marked: bool = False;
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

edge HasItem: Plan --> Item {}

edge HasPerson: Plan --> Person {}

edge HasTeam: Plan --> Team {}

edge Member: Team --> Person {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

def kind_of(i: Item) -> str;

def duration_of(i: Item) -> int;

def done_in(i: Item, memo: dict[str, bool], busy: set[str]) -> bool;

def is_done(i: Item) -> bool;

def status_of(i: Item) -> str;

def lead_of(i: Item) -> Person | None;

def helpers_of(i: Item) -> list[Person];

def approver_of(i: Item) -> Person | None;

def owner_of(i: Item) -> Person | None;

def by_name(i: Item) -> str;

def items_of(plan: Plan) -> list[Item];

def people_of(plan: Plan) -> list[Person];

def teams_of(plan: Plan) -> list[Team];

def item_named(plan: Plan, called: str) -> Item | None;

def person_named(plan: Plan, called: str) -> Person | None;

def team_named(plan: Plan, called: str) -> Team | None;

def find_item(plan: Plan, called: str) -> Item;

def find_person(plan: Plan, called: str) -> Person;

def find_team(plan: Plan, called: str) -> Team;

def waits_of(i: Item) -> list[WaitsFor];

def waiters_of(i: Item) -> list[WaitsFor];

def wait_target(e: WaitsFor) -> Item;

def wait_source(e: WaitsFor) -> Item;

def prerequisites(i: Item) -> list[Item];

def dependents(i: Item) -> list[Item];
