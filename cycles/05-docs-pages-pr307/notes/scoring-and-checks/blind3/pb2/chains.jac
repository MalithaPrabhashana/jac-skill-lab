"""Questions about chains of waits: what holds an item up, what slips with it, what is ready, and where loops are.

Each question is a walker that keeps its own record of where it has been, so a plan with shared items,
many paths between two items, or a loop never lists an item twice and never walks forever.
"""

walker Reach {
    has forward: bool = True,
        steps: dict[str, int] = {},
        found: list[Item] = [];

    can spread with Item entry;
}

walker FirstUnowned {
    has seen: set[str] = set(),
        answer: Item | None = None,
        steps: int = 0,
        depth: dict[str, int] = {};

    can look with Item entry;
}

walker Path {
    has goal: Item,
        seen: set[str] = set(),
        came_from: dict[str, Item] = {},
        reached: bool = False;

    can spread with Item entry;
}

def reach(start: Item, forward: bool) -> list[tuple[Item, int]];
def blocked_by(it: Item) -> list[tuple[Item, int]];
def impact(it: Item) -> list[tuple[Item, int]];
def ready -> list[Item];
def unowned(it: Item) -> tuple[Item, int] | None;
def path_between(start: Item, goal: Item) -> list[Item];
def loop_if_waits(waiter: Item, on: Item) -> list[Item];
def loops -> list[list[Item]];
def loop_text(loop: list[Item]) -> str;
