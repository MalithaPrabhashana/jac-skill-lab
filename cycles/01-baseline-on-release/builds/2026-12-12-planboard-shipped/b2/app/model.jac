import from datetime { date }

obj PlanError(Exception) {}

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
    def days -> int;
    def a_kind -> str;
}

node Task(Item) {
    has estimate: int;

    override def kind -> str;
    override def days -> int;
}

node Approval(Item) {
    override def kind -> str;
    override def days -> int;
}

node Milestone(Item) {
    override def kind -> str;
}

node Plan {
    has name: str,
        start: date,
        holidays: list[date] = [];

    def items -> list[Item];
    def people -> list[Person];
    def teams -> list[Team];

    def item(called: str) -> Item;

    def person(called: str) -> Person;

    def team(called: str) -> Team;
}

edge HasItem: Plan --> Item {}

edge HasPerson: Plan --> Person {}

edge HasTeam: Plan --> Team {}

edge Member: Team --> Person {}

edge Approves: Person --> Approval {}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";

    def waiter -> Item;
    def needed -> Item;
}
