"""The plan as a graph: work items, people, teams, and who waits for whom."""

obj PlanError(Exception) {}

node Plan {
    has project: str,
        start: str,
        holidays: list[str] = [];
}

node Item {
    has name: str,
        title: str = "",
        done: bool = False;

    def kind -> str;
}

node Task(Item) {
    has estimate: int = 0;

    override def kind -> str;
}

node Approval(Item) {
    override def kind -> str;
}

node Milestone(Item) {
    override def kind -> str;
}

node Person {
    has name: str;
}

node Team {
    has name: str;
}

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

edge Leads: Person --> Task {}

edge Helps: Person --> Task {}

edge Approves: Person --> Approval {}

edge Member: Team --> Person {}
