"""Questions about chains of waits: what holds an item up, what moves when it slips, and loops."""

walker Reach {
    has back: bool = False,
        target: Item | None = None,
        found: bool = False,
        steps: dict[str, int] = {},
        parent: dict[str, Item] = {},
        order: list[Item] = [];

    can start with Item entry;
}

obj Step {
    has item: Item,
        steps: int;
}

walker Unowned {
    has seen: dict[str, int] = {},
        found: Item | None = None,
        steps: int = 0;

    can start with Item entry;
}

def needs_owner(item: Item) -> bool;
def reach(start: Item, back: bool) -> Reach;
def blocked_by(item: Item) -> list[Step];
def impact(item: Item) -> list[Step];
def ready -> list[Item];
def unowned(item: Item) -> Step | None;
def find_loop(items: list[Item]) -> list[Item];
def all_loops -> list[list[Item]];
def loop_through(item: Item, other: Item) -> list[Item];
