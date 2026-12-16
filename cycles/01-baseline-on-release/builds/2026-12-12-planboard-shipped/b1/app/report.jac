def status(item: Item) -> str;

def size(item: Item) -> str;

def days(n: int) -> str;

def listed(names: list[str]) -> str;

def item_line(item: Item) -> str;

def items_report(plan: Plan) -> list[str];

def people_report(plan: Plan) -> list[str];

def teams_report(plan: Plan) -> list[str];

def item_report(item: Item) -> list[str];

def wait_line(other: Item, wait_edge: Waits) -> str;

def person_report(person: Person) -> list[str];

def open_leads(person: Person) -> int;

def team_report(team: Team) -> list[str];

def count(n: int, what: str) -> str;

def link_line(link: Link) -> str;

def links_report(item: Item, links: list[Link], none: str) -> list[str];

def blockers_report(item: Item) -> list[str];

def impact_report(item: Item) -> list[str];

def unowned_report(item: Item) -> list[str];

def ready_line(item: Item) -> str;

def ready_report(plan: Plan) -> list[str];

def dated_line(dated: Dated) -> str;

def schedule_report(plan: Plan, longer: Item | None, extra: int) -> list[str];
