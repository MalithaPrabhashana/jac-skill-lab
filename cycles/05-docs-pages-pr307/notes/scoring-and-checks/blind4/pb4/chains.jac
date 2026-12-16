"""Chains through the waits: what holds an item up, what slips with it, what can start now, who is missing, and loops."""

obj Step {
    has item: Item,
        steps: int;
}

walker Chain {
    has forward: bool = True,
        dist: dict[str, int] = {},
        found: list[Step] = [];

    can step with Item entry;
}

walker Unowned {
    has dist: dict[str, int] = {},
        found: Item | None = None,
        steps: int = 0;

    can look with Item entry;
}

walker Trace {
    has target: str,
        parent: dict[str, Item] = {},
        reached: bool = False;

    can follow with Item entry;
}

def blocked_by(i: Item) -> list[Step];

def impact(i: Item) -> list[Step];

def ready(plan: Plan) -> list[Item];

def nearest_unowned(i: Item) -> Step | None;

def path_between(start: Item, goal: Item) -> list[Item];

def loop_if_waits(waiter: Item, on: Item) -> list[Item];

def loop_text(loop: list[Item]) -> str;

def find_loops(plan: Plan) -> list[list[Item]];

def wait_for(plan: Plan, waiter: str, on: str, gap: int, reason: str) -> Item;
