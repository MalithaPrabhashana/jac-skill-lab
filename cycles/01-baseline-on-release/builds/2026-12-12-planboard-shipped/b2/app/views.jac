import from datetime { date }

def count(n: int, what: str) -> str;

def columns(rows: list[list[str]]) -> list[str];

def state(item: Item) -> str;

def size(item: Item) -> str;

def people_on(item: Item) -> str;

def list_items(plan: Plan) -> list[str];

def list_people(plan: Plan) -> list[str];

def list_teams(plan: Plan) -> list[str];

def list_holidays(plan: Plan) -> list[str];

def roles(item: Item) -> list[tuple[str, list[Person]]];

def gap_and_reason(w: Waits) -> str;

def indented(title: str, rows: list[list[str]], empty: str) -> list[str];

def show_item(item: Item) -> list[str];

def show_person(person: Person) -> list[str];

def show_team(team: Team) -> list[str];

def step_row(step: Step) -> list[str];

def show_blocked_by(item: Item) -> list[str];

def show_impact(item: Item) -> list[str];

def show_unowned(item: Item) -> list[str];

def show_ready(plan: Plan) -> list[str];

def day_text(day: date) -> str;

def schedule_rows(planned: Schedule) -> list[str];

def show_schedule(plan: Plan) -> list[str];

def show_what_if(plan: Plan, late: Item, extra: int) -> list[str];
