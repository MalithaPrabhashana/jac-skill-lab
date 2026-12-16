"""Chains of waiting: what holds an item up, what moves when it slips, what can start now, and loops."""

obj Reach {
    has item: Item,
        steps: int;
}

walker Spread {
    has upstream: bool = True,
        steps: dict[str, int] = {},
        found: list[Reach] = [];

    can at_item with Item entry;
}

walker FindUnowned {
    has steps: dict[str, int] = {},
        found: Reach | None = None;

    can at_item with Item entry;
}

def next_of(it: Item, upstream: bool) -> list[Item];
def blocked_by(it: Item) -> list[Reach];
def impact_of(it: Item) -> list[Reach];
def nearest_unowned(it: Item) -> Reach | None;
def ready_items -> list[Item];
def path_between(start: Item, goal: Item) -> list[Item];
def loop_through(start: Item, goal: Item) -> list[Item];
def find_loops -> list[list[Item]];
def loop_text(loop: list[Item]) -> str;
