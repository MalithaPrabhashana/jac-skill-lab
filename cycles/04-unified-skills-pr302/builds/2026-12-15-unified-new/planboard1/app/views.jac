"""What the plan says, as lines of text: the lists of items, people and teams, and one thing shown."""

def table(rows: list[list[str]]) -> list[str];
def status_of(item: Item) -> str;
def role_of(person: Person, item: Item) -> str | None;
def wait_text(w: Wait) -> str;
def list_items(open_only: bool) -> list[str];
def list_people -> list[str];
def list_teams -> list[str];
def list_holidays -> list[str];
def show(name: str) -> list[str];
def show_item(item: Item) -> list[str];
def show_person(person: Person) -> list[str];
def show_team(team: Team) -> list[str];
def summary -> list[str];
def who_line(item: Item) -> str;
def step_rows(steps: list[Step]) -> list[str];
def show_blocked_by(name: str) -> list[str];
def show_impact(name: str) -> list[str];
def show_ready -> list[str];
def show_unowned(name: str) -> list[str];
def show_schedule(what_if: str | None, more: int) -> list[str];
