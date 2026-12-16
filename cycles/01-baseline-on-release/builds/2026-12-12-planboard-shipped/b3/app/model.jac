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

    def kind -> str abst;

    def kind_text -> str;

    def days -> int abst;
    def unowned -> bool abst;
}

node Work(Item) {}

node Task(Work) {
    has estimate: int = 1;

    override def kind -> str;

    override def days -> int;

    override def unowned -> bool;
}

node Approval(Work) {
    override def kind -> str;

    override def days -> int;

    override def unowned -> bool;
}

node Milestone(Item) {
    override def kind -> str;

    override def days -> int;

    override def unowned -> bool;
}

node Plan {
    has project: str,
        start: date,
        holidays: list[date] = [];

    def people -> list[Person];

    def teams -> list[Team];

    def items -> list[Item];

    def person(called: str) -> Person;

    def team(called: str) -> Team;

    def item(called: str) -> Item;
}

edge Holds: Plan --> Person | Team | Item {}

edge Member: Team --> Person {}

edge OnItem: Person --> Item {
    def role -> str abst;
}

edge Leads(OnItem): Person --> Task {
    override def role -> str;
}

edge Helps(OnItem): Person --> Task {
    override def role -> str;
}

edge Approves(OnItem): Person --> Approval {
    override def role -> str;
}

def parse_day(text: str) -> date;

edge Waits: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}
