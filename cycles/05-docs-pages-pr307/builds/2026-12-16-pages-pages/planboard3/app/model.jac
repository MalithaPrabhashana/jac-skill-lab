"""The plan as a graph: work items, people and teams, and who waits for and works on what."""

obj PlanError(Exception) {}

obj UsageError(Exception) {}

node Project {
    has name: str,
        start: str,
        holidays: dict[str, str] = {};
}

node Item {
    has name: str,
        title: str = "",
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

obj Link {
    has other: Item,
        gap: int = 0,
        reason: str = "";
}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

edge Member: Team --> Person {}

edge Works: Person --> Task {
    has role: str = "lead";
}

edge Approves: Person --> Approval {}

def kind_of(it: Item) -> str;

def duration(it: Item) -> int;

def project -> Project;

def all_items -> list[Item];

def all_people -> list[Person];

def all_teams -> list[Team];

def find_item(called: str) -> Item | None;

def find_person(called: str) -> Person | None;

def find_team(called: str) -> Team | None;

def item(called: str) -> Item;

def person(called: str) -> Person;

def team(called: str) -> Team;

def name_taken(called: str) -> bool;

def lead_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def approver_of(it: Item) -> Person | None;

def has_owner(it: Item) -> bool;

def is_done(it: Item) -> bool;

def done_within(it: Item, known: dict[str, bool], pending: set[str]) -> bool;

def status_of(it: Item) -> str;

def waits_for(it: Item) -> list[Link];

def waited_by(it: Item) -> list[Link];
