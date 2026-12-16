"""Chains through the plan's waits: what holds an item up, what it moves, what can start, and loops."""

walker Reach {
    has upstream: bool = True,
        steps: dict[str, int] = {},
        found: list[Item] = [];

    can step with Item entry;
}

walker FindUnowned {
    has origin: str,
        steps: dict[str, int] = {},
        hit: Item | None = None;

    can step with Item entry;
}

obj Reached {
    has item: Item,
        steps: int;
}

def needs_owner(it: Item) -> bool;

def reach(start: Item, upstream: bool) -> list[Reached];

def blocked_by(it: Item) -> list[Reached];

def impact(it: Item) -> list[Reached];

def unowned(it: Item) -> Reached | None;

def ready -> list[Item];

def path_between(start: Item, goal: Item) -> list[Item];

def loop_if_waits(it: Item, on: Item) -> list[Item];

def all_loops -> list[list[Item]];

def loop_text(cycle: list[Item]) -> str;
