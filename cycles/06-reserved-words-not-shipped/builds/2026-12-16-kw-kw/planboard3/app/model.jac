"""The plan as a graph: work items, people and teams, and who does and waits for what."""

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
        done: bool = False;

    def kind -> str;
    def length -> int;
}

node Task(Item) {
    has estimate: int = 0;

    override def kind -> str;
    override def length -> int;
}

node Approval(Item) {
    override def kind -> str;
    override def length -> int;
}

node Milestone(Item) {
    override def kind -> str;
    override def length -> int;
}

edge Member: Team --> Person {}

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

def the_plan -> Plan;
def items -> list[Item];
def people -> list[Person];
def teams -> list[Team];
def item_named(called: str) -> Item | None;
def person_named(called: str) -> Person | None;
def team_named(called: str) -> Team | None;
def find_item(called: str) -> Item;
def find_person(called: str) -> Person;
def find_team(called: str) -> Team;
def lead_of(it: Item) -> Person | None;
def helpers_of(it: Item) -> list[Person];
def approver_of(it: Item) -> Person | None;
def owner_of(it: Item) -> Person | None;
def wait_on(waiter: Item, target: Item) -> Waits | None;
def waits_for(it: Item) -> list[Item];
def waited_by(it: Item) -> list[Item];
def is_done(it: Item) -> bool;
def done_within(it: Item, known: dict[str, bool]) -> bool;
def is_open(it: Item) -> bool;
