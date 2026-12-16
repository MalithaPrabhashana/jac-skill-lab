"""The plan as a graph under root: the project, its work items, people, teams and the edges between them.

An item waits for another along a WaitsFor edge, from the item that waits to the item it waits for.
People lead and help tasks, approve approvals and belong to teams.
"""

obj PlanError(Exception) {}

obj UsageError(Exception) {}

node Project {
    has title: str,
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

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge MemberOf: Person --> Team {}

def clear_plan;
def project -> Project;
def all_items -> list[Item];
def all_people -> list[Person];
def all_teams -> list[Team];
def item_named(called: str) -> Item | None;
def person_named(called: str) -> Person | None;
def team_named(called: str) -> Team | None;
def find_item(called: str) -> Item;
def find_person(called: str) -> Person;
def find_team(called: str) -> Team;
def kind_of(item: Item) -> str;
def duration_of(item: Item) -> int;
def lead_of(item: Item) -> Person | None;
def approver_of(item: Item) -> Person | None;
def owner_of(item: Item) -> Person | None;
def helpers_of(item: Item) -> list[Person];
def teams_of(person: Person) -> list[Team];
def members_of(team: Team) -> list[Person];
def waits_out(item: Item) -> list[WaitsFor];
def waits_in(item: Item) -> list[WaitsFor];
def wait_source(link: WaitsFor) -> Item;
def wait_target(link: WaitsFor) -> Item;
def is_done(item: Item) -> bool;
def settled(item: Item, known: dict[str, bool], on_path: set[str]) -> bool;
def is_open(item: Item) -> bool;
def name_of_item(item: Item) -> str;
