import from datetime { date }

def check_name(name: str) -> str;

def check_estimate(days: int) -> int;

def new_plan(project: str, start: date) -> Plan;

def refuse_taken(what: str, name: str, taken: list[str]);

def add_person(plan: Plan, name: str) -> Person;

def add_team(plan: Plan, name: str) -> Team;

def add_task(plan: Plan, name: str, estimate: int) -> Task;

def add_approval(plan: Plan, name: str, approver: Person) -> Approval;

def add_milestone(plan: Plan, name: str) -> Milestone;

def approve(person: Person, approval: Approval);

def join(person: Person, team: Team);

def add_holiday(plan: Plan, day: date);

def finish(item: Item);

def assign(person: Person, item: Item, lead: bool);

def link(item: Item, other: Item, gap: int, reason: str);

def wait_for(item: Item, other: Item, gap: int, reason: str);

def check_wait(gap: int, reason: str);
