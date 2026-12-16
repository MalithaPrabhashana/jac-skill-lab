"""Chains of waits: what blocks an item, what an item holds up, what is ready, and the loops in a plan.

Every walk keeps its own record of where it has been, so a loop or many paths to one item never make
it visit an item twice or run forever.
"""

obj Reached {
    has item: Item,
        steps: int;
}

walker Spread {
    has forward: bool = True,
        steps: dict[str, int] = {},
        found: list[Reached] = [];

    can at_item with Item entry;
}

walker FindUnowned {
    has steps: dict[str, int] = {},
        found: Reached | None = None;

    can at_item with Item entry;
}

walker PathTo {
    has goal: str,
        came_from: dict[str, Item] = {},
        reached: bool = False;

    can at_item with Item entry;
}

def spread(start: Item, forward: bool) -> list[Reached];
def blocked_by(item: Item) -> list[Reached];
def impact_of(item: Item) -> list[Reached];
def ready_items -> list[Item];
def unowned_before(item: Item) -> Reached | None;
def path_between(source: Item, goal: Item) -> list[Item];
def loop_if_waits(item: Item, on: Item) -> list[Item];
def loop_text(loop: list[Item]) -> str;
def find_loops -> list[list[Item]];
def loop_problems -> list[str];
