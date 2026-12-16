import from datetime { date }

def clean_name(text: str) -> str;

def new_plan(name: str, start: date) -> Plan;

def add_person(plan: Plan, name: str) -> Person;

def add_team(plan: Plan, name: str) -> Team;

def join_team(person: Person, team: Team);

def free_item_name(plan: Plan, name: str) -> str;

def add_task(plan: Plan, name: str, estimate: int) -> Task;

def add_approval(plan: Plan, name: str, approver: Person) -> Approval;

def add_milestone(plan: Plan, name: str) -> Milestone;

def add_holiday(plan: Plan, day: date);

def mark_done(item: Item);

def assign(task: Item, person: Person, role: str);

def add_wait(item: Item, needed: Item, gap: int = 0, reason: str = "");
