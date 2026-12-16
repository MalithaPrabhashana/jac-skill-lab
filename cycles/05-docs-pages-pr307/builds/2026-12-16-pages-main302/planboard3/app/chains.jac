"""Chains of waiting: what holds an item up, what moves when it slips, what is ready, and the loops a plan must not have.

Every walk keeps the items it has met, so a plan with a loop, or with many paths to one item, is walked once per item.
"""

obj Step {
    has item: Item,
        steps: int;
}

walker MilestoneCheck {
    has seen: set[str] = set(),
        blocked: bool = False;

    can at_item with Item entry;
}

walker Reach {
    has forward: bool = False,
        skip_done: bool = False,
        goal: str = "",
        depth: dict[str, int] = {},
        came_from: dict[str, str] = {},
        order: list[Item] = [],
        reached: bool = False,
        last: str = "";

    can at_item with Item entry;
}

walker FirstUnowned(Reach) {
    has found: list[Item] = [];

    can check with Item entry;
}

def is_done(it: Item) -> bool;
def is_open(it: Item) -> bool;
def blocked_by(it: Item) -> list[Step];
def impact(it: Item) -> list[Step];
def ready -> list[Item];
def unowned(it: Item) -> Step | None;
def loop_through(it: Item, before: Item) -> list[str];
def add_wait(it: Item, before: Item, gap: int = 0, reason: str = "");
def loops -> list[list[str]];
def loop_text(names: list[str]) -> str;
