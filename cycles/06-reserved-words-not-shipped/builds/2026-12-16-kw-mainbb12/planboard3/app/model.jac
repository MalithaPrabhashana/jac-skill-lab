"""The plan as a graph under root: the project, its people and teams, its work items and who and what each waits on."""

obj PlanError(Exception) {}

obj UsageError(Exception) {}

node Plan {
    has project: str,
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
        seq: int = 0,
        done: bool = False;

    def kind -> str;

    def duration -> int;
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
}

edge Member: Team --> Person {}

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

obj Link {
    has other: Item,
        gap: int,
        reason: str;
}

def the_plan -> Plan;

def all_items -> list[Item];

def all_people -> list[Person];

def all_teams -> list[Team];

def find_item(called: str) -> Item | None;

def find_person(called: str) -> Person | None;

def find_team(called: str) -> Team | None;

def need_item(called: str) -> Item;

def need_person(called: str) -> Person;

def need_team(called: str) -> Team;

def next_seq -> int;

def waits_for(it: Item) -> list[Link];

def waited_on_by(it: Item) -> list[Link];

def lead_of(it: Item) -> Person | None;

def helpers_of(it: Item) -> list[Person];

def approver_of(it: Item) -> Person | None;

def has_owner(it: Item) -> bool;

def teams_of(p: Person) -> list[Team];

def members_of(t: Team) -> list[Person];

def is_done(it: Item) -> bool;

def done_within(it: Item, known: dict[str, bool], active: set[str]) -> bool;

def clear_plan;
