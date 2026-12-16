"""Chains of waits: what holds an item up, what moves if it slips, what is ready, and the nearest item with no owner."""

obj Reached {
    has item: Item,
        steps: int;
}

walker Reach {
    has forward: bool = False,
        looped: bool = False,
        steps: dict[str, int] = {},
        found: list[Reached] = [];

    can step with Item entry;
}

walker FindUnowned {
    has board: Board,
        steps: dict[str, int] = {},
        found: Reached | None = None;

    can step with Item entry;
}

walker FindPath {
    has goal: str,
        came_from: dict[str, Item] = {},
        reached: bool = False;

    can step with Item entry;
}

def needs_owner(b: Board, it: Item) -> bool;

def nearest_first(found: list[Reached]) -> list[Reached];

def blocked_by(it: Item) -> list[Reached];

def impact(it: Item) -> list[Reached];

def ready(b: Board) -> list[Item];

def unowned(b: Board, it: Item) -> Reached | None;

def wait_path(start: Item, goal: Item) -> list[Item];

def loop_if_waits(it: Item, before: Item) -> list[Item];

def loop_text(names: list[str]) -> str;

def in_loop(it: Item) -> bool;
