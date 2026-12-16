"""Chains of waiting: what holds an item up, what moves with it, what is ready, and loops."""

walker Reach {
    has forward: bool = True,
        steps: dict[str, int] = {},
        found: list[Item] = [];

    can at_item with Item entry;
}

walker FindUnowned {
    has steps: dict[str, int] = {},
        found: Item | None = None,
        distance: int = 0;

    can at_item with Item entry;
}

walker PathTo {
    has target: str,
        came_from: dict[str, Item] = {},
        reached: bool = False;

    can at_item with Item entry;
}

def by_name(items: list[Item]) -> list[Item];
def nearest_first(found: list[tuple[Item, int]]) -> list[tuple[Item, int]];
def needs_owner(i: Item) -> bool;
def blocked_by(i: Item) -> list[tuple[Item, int]];
def impact(i: Item) -> list[tuple[Item, int]];
def ready_items(items: list[Item]) -> list[Item];
def unowned(i: Item) -> tuple[Item, int] | None;
def path_between(start: Item, goal: Item) -> list[Item];
def loop_if_waits(i: Item, other: Item) -> list[Item];
def find_loops(items: list[Item]) -> list[list[Item]];
def loop_text(loop: list[Item]) -> str;
