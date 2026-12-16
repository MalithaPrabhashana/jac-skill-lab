"""Chains through the plan: what holds an item up, what moves if it slips, what can start now, and loops."""

obj Reach {
    has item: Item,
        steps: int;
}

walker Chain {
    has forward: bool = False,
        steps: dict[str, int] = {},
        found: list[Reach] = [];

    can step with Item entry;
}

walker FirstUnowned {
    has steps: dict[str, int] = {},
        found: Reach | None = None;

    can step with Item entry;
}

walker PathTo {
    has goal: Item,
        came_from: dict[str, Item] = {},
        reached: bool = False;

    can step with Item entry;
}

def blocked_by(it: Item) -> list[Reach];
def impact(it: Item) -> list[Reach];
def needs_owner(it: Item) -> bool;
def first_unowned(it: Item) -> Reach | None;
def ready_items -> list[Item];
def path_between(start: Item, goal: Item) -> list[Item];
def loop_if_waits(waiter: Item, on: Item) -> list[Item];
def loop_text(loop: list[Item]) -> str;
def collect_loops(
    it: Item, color: dict[str, int], stack: list[Item], seen: set[str], loops: list[list[Item]]
);
def find_loops -> list[list[Item]];
