"""Chains of waits: what holds an item up, what moves when it slips, what is ready, unowned work, and loops."""

obj Step {
    has item: Item,
        steps: int;
}

walker Chain {
    has upstream: bool = True,
        open_only: bool = False,
        reached: list[Step] = [],
        distance: dict[str, int] = {},
        parent: dict[str, Item] = {},
        loops_back: bool = False;

    can walk with Item entry;
}

walker FindUnowned {
    has distance: dict[str, int] = {},
        found: Item | None = None,
        steps: int = 0;

    can walk with Item entry;
}

def needs_owner(it: Item) -> bool;

def blocked_by(it: Item) -> Chain;

def impact_of(it: Item) -> Chain;

def nearest_unowned(it: Item) -> Step | None;

def ready_items -> list[Item];

def wait_path(start: Item, goal: Item) -> list[Item];

def loop_through(it: Item) -> list[Item];

def would_loop(waiter: Item, on: Item) -> list[Item];

def find_loops -> list[list[Item]];

def loop_text(cycle: list[Item]) -> str;
