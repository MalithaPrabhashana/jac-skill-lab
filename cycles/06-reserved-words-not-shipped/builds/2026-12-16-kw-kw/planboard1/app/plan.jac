"""The plan as a graph: people, teams, work items, who is on what, and which item waits for which."""

glob done_cache: dict[str, bool] = {};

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
    def lead -> Person | None;
    def helpers -> list[Person];
    def approver -> Person | None;
    def prerequisites -> list[Item];
    def dependents -> list[Item];
}

node Task(Item) {
    has estimate: int = 1;
}

node Approval(Item) {}

node Milestone(Item) {}

edge Member: Team --> Person {}

edge Leads: Person --> Item {}

edge Helps: Person --> Item {}

edge Approves: Person --> Item {}

edge WaitsFor: Item --> Item {
    has gap: int = 0,
        reason: str = "";
}

obj Wait {
    has waiter: Item,
        on: Item,
        gap: int,
        reason: str;
}

node Plan {
    has project: str,
        start: str,
        holidays: list[str] = [];

    def people -> list[Person];
    def teams -> list[Team];
    def items -> list[Item];
    def find_person(called: str) -> Person | None;
    def find_team(called: str) -> Team | None;
    def find_item(called: str) -> Item | None;
    def person(called: str) -> Person;
    def team(called: str) -> Team;
    def item(called: str) -> Item;
    def add_person(called: str) -> Person;
    def add_team(called: str) -> Team;
    def join(who: str, team_name: str);
    def leave(who: str, team_name: str);
    def add_task(called: str, estimate: int) -> Task;
    def add_approval(called: str, approver_name: str) -> Approval;
    def add_milestone(called: str) -> Milestone;
    def mark_done(called: str) -> bool;
    def reopen(called: str) -> bool;
    def assign(who: str, item_name: str, role: str);
    def unassign(who: str, item_name: str);
    def add_holiday(day: str) -> bool;
    def remove_holiday(day: str) -> bool;
}

def check_name(what: str, called: str);
def is_done(it: Item) -> bool;
def done_in(it: Item, memo: dict[str, bool]) -> bool;
def owner(it: Item) -> Person | None;
def teams_of(p: Person) -> list[Team];
def members_of(t: Team) -> list[Person];
def items_led(p: Person) -> list[Item];
def items_helped(p: Person) -> list[Item];
def items_approved(p: Person) -> list[Item];
def wait_edge(waiter: Item, on: Item) -> WaitsFor | None;
def waits_of(waiter: Item) -> list[Wait];
def waits_on(on: Item) -> list[Wait];
def link_wait(waiter: Item, on: Item, gap: int, reason: str);
def unlink_wait(waiter: Item, on: Item) -> bool;
