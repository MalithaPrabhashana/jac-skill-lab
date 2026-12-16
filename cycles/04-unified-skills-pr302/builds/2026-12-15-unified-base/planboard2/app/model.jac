"""The plan as a graph: its items, people and teams, and the waits and roles that join them."""

obj PlanError(Exception) {}

node Plan {
    has project: str,
        start: str,
        holidays: dict[str, str] = {};

    def items -> list[Item];

    def people -> list[Person];

    def teams -> list[Team];

    def item(called: str) -> Item;

    def person(called: str) -> Person;

    def team(called: str) -> Team;

    def has_item(called: str) -> bool;

    def has_person(called: str) -> bool;

    def has_team(called: str) -> bool;

    def add_person(called: str) -> Person;

    def add_team(called: str) -> Team;

    def add_task(called: str, estimate: int, done: bool = False) -> Task;

    def add_approval(called: str, done: bool = False) -> Approval;

    def add_milestone(called: str) -> Milestone;
}

node Person {
    has name: str;

    def teams -> list[Team];
}

node Team {
    has name: str;

    def members -> list[Person];

    def admit(person: Person);
}

node Item {
    has name: str,
        done: bool = False;

    def kind -> str;

    def days -> int;

    def lead -> Person | None;

    def helpers -> list[Person];

    def finished -> bool;

    def waits_on -> list[Item];

    def waited_by -> list[Item];

    def wait_on(before: Item) -> WaitsFor | None;

    def wait_for(before: Item, gap: int = 0, reason: str = "");

    def describe -> str;
}

node Task(Item) {
    has estimate: int;

    override def kind -> str;

    override def days -> int;

    override def lead -> Person | None;

    override def helpers -> list[Person];

    override def describe -> str;

    def set_lead(person: Person);

    def add_helper(person: Person);

    def release(person: Person);
}

node Approval(Item) {
    override def kind -> str;

    override def days -> int;

    override def lead -> Person | None;

    override def describe -> str;

    def set_approver(person: Person);
}

node Milestone(Item) {
    override def kind -> str;

    override def finished -> bool;

    def reached(path: set[str], known: dict[str, bool]) -> bool;

    override def describe -> str;
}

edge Member: Team --> Person {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

def new_plan(project: str, start: str) -> Plan;

def by_name(items: list[Item]) -> list[Item];
