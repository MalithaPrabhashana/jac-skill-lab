"""Chains of waits: what holds an item up, what moves if it slips, what can start, and loops."""

obj Step {
    has item: Item,
        steps: int;
}

def by_item_name(xs: list[Item]) -> list[Item];

walker Reach {
    has forward: bool = True,
        steps: dict[str, int] = {},
        found: list[Step] = [];

    can spread with Item entry;
}

walker FirstUnowned {
    has steps: dict[str, int] = {},
        found: Step | None = None;

    can look with Item entry;
}

walker PathTo {
    has goal: str,
        came_from: dict[str, Item] = {},
        seen: set[str] = set(),
        reached: bool = False;

    can follow with Item entry;
}

def ordered(found: list[Step]) -> list[Step];

def blocked_by(it: Item) -> list[Step];

def impact(it: Item) -> list[Step];

def needs_owner(it: Item) -> bool;

def first_unowned(it: Item) -> Step | None;

def ready_items -> list[Item];

def path_between(src: Item, dst: Item) -> list[Item];

def loop_if_waits(it: Item, on: Item) -> list[Item];

def find_loop -> list[Item];

def loop_text(cycle: list[Item]) -> str;
