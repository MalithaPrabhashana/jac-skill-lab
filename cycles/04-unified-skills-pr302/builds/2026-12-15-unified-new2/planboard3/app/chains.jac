"""Chains of waits: what holds an item up, what moves when it slips, what is ready, and the loops in a plan.

Every walk keeps a record of the items it has reached, so an item is listed once however many paths
lead to it, and a plan with a loop is walked to the end like any other.
"""

obj Reached {
    has item: Item,
        steps: int;
}

walker Reach {
    has back: bool = False,
        steps: dict[str, int] = {},
        found: list[Reached] = [];

    can spread with Item entry;
}

walker FindUnowned {
    has origin: str = "",
        seen: set[str] = set(),
        steps: dict[str, int] = {},
        found: Task | None = None,
        found_steps: int = 0;

    can spread with Item entry;
}

walker FindPath {
    has goal: str,
        parent: dict[str, Item] = {},
        seen: set[str] = set(),
        reached: bool = False;

    can spread with Item entry;
}

def reach(item: Item, back: bool) -> list[Reached];
def blocked_by(item: Item) -> list[Reached];
def impact_of(item: Item) -> list[Reached];
def ready_items -> list[Item];
def unowned_behind(item: Item) -> Reached | None;
def path_between(start: Item, goal: Item) -> list[Item];
def loop_if_waits(item: Item, on: Item) -> list[Item];
def cycle_through(item: Item) -> list[Item];
def loops -> list[list[Item]];
def loop_text(cycle: list[Item]) -> str;
