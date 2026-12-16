"""The plain text planboard prints: lists of items, people and teams, and the page for one of them."""

def status_of(it: Item) -> str;
def size_of(it: Item) -> str;
def columns(rows: list[list[str]]) -> list[str];
def item_lines(items: list[Item]) -> list[str];
def people_lines(people: list[Person]) -> list[str];
def team_lines(teams: list[Team]) -> list[str];
def item_page(it: Item) -> list[str];
def person_page(p: Person) -> list[str];
def team_page(t: Team) -> list[str];
def wait_line(other: Item, w: Waits) -> str;
def chain_lines(chain: list[tuple[Item, int]]) -> list[str];
def schedule_lines(s: Schedule) -> list[str];
