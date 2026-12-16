import from datetime { date }

obj PlanError(Exception) {}

enum Role {
    LEAD = "lead",
    HELPER = "helper",
    APPROVER = "approver",
}

obj Job {
    has person: Person,
        item: Item,
        role: Role;
}

node Named {
    has name: str;
}

node Person(Named) {
    def teams -> list[Team];
    def jobs -> list[Job];
}

node Team(Named) {
    def members -> list[Person];
}

node Item(Named) {
    has done: bool = False;

    def kind -> str abst;
    def days -> int abst;
    def mark_done;
    def jobs -> list[Job];
    def holdups -> list[Item];
}

node Task(Item) {
    has estimate: int;

    override def kind -> str;

    override def days -> int;

    override def jobs -> list[Job];

    def lead -> Person | None;

    def helpers -> list[Person];

    def assign(person: Person, role: Role);
}

node Approval(Item) {
    override def kind -> str;

    override def days -> int;

    override def jobs -> list[Job];

    def approver -> Person;
}

node Milestone(Item) {
    override def kind -> str;

    override def days -> int;

    override def mark_done;
}

edge Holds: Plan --> Named {}

edge Member: Team --> Person {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

edge Approves: Person --> Approval {}

node Plan {
    has project: str,
        start: date,
        holidays: set[date] = set();

    def items -> list[Item];

    def people -> list[Person];

    def teams -> list[Team];

    def item(called: str) -> Item;

    def person(called: str) -> Person;

    def team(called: str) -> Team;

    def add_person(called: str) -> Person;

    def add_team(called: str) -> Team;

    def add_item(item: Item);

    def add_task(called: str, estimate: int, lead: Person | None = None) -> Task;

    def add_milestone(called: str) -> Milestone;

    def add_approval(called: str, approver: Person) -> Approval;

    def settle;
}

def join_team(person: Person, team: Team);

walker Settle {
    can begin with Plan entry;

    can reach with Milestone entry;
}
