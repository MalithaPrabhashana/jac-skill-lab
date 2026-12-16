"""Chains of waits: what holds an item up, what moves when it slips, the loops a plan must not have.

Every walk is breadth-first and records each item the first time it is reached, so an item reached
by many paths is counted once, at its nearest distance, and a loop ends the walk instead of hanging it.
"""

walker Reach {
    has downstream: bool = False,
        steps: dict[str, int] = {},
        parent: dict[str, Item] = {},
        found: list[Item] = [];

    can step with Item entry;
}

walker FirstUnowned(Reach) {
    has hit: Item | None = None;

    can test_item with Item entry;
}

obj Link {
    has item: Item,
        steps: int;
}

def by_name(xs: list[Item]) -> list[Item];

def reach(start: Item, downstream: bool) -> Reach;

def links(w: Reach) -> list[Link];

def blocked_by(i: Item) -> list[Link];

def impact(i: Item) -> list[Link];

def ready_items -> list[Item];

def first_unowned(i: Item) -> Item | None;

def path_between(start: Item, goal: Item) -> list[Item];

def loop_text(loop: list[Item]) -> str;

def add_wait(item_name: str, on_name: str, gap: int, reason: str) -> Waits;

def remove_wait(item_name: str, on_name: str);

def find_loops -> list[list[Item]];
