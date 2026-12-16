def table(rows: list[list[str]]) -> list[str];

def days_text(n: int) -> str;

def state(item: Item) -> str;

def names(people: list[Person]) -> str;

def who(item: Item) -> str;

def items_lines(plan: Plan) -> list[str];

def people_lines(plan: Plan) -> list[str];

def teams_lines(plan: Plan) -> list[str];

def item_lines(item: Item) -> list[str];

def length(item: Item) -> str;

def wait_row(link: Waits, other: Item) -> list[str];

def person_lines(person: Person) -> list[str];

def team_lines(team: Team) -> list[str];

def open_text(n: int) -> str;

def item_row(item: Item) -> list[str];

def steps_text(n: int) -> str;

def reached_lines(reached: list[Reached]) -> list[str];

def schedule_lines(planned: Schedule) -> list[str];
