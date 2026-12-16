"""Chains of waits: what holds an item up, what slips with it, what can start, and where the loops are."""

walker Reach {
    has upstream: bool = True,
        depth: dict[str, int] = {},
        reports: list[Item] = [];

    can step with Item entry;
}

walker SeekUnowned {
    has seen: set[str] = set(),
        steps: dict[str, int] = {},
        hit: Item | None = None;

    can step with Item entry;
}

walker Trace {
    has goal: str,
        parent: dict[str, Item] = {},
        reached: bool = False;

    can step with Item entry;
}

obj Reached {
    has item: Item,
        steps: int;
}

def reach(start: Item, upstream: bool) -> list[Reached];

def lacks_owner(item: Item) -> bool;

def nearest_unowned(start: Item) -> Reached | None;

def path_between(start: Item, goal: Item) -> list[Item];

def loop_text(loop: list[Item]) -> str;

def ready_items -> list[Item];

def find_loops -> list[list[Item]];

def wait_for(waiter_name: str, target_name: str, gap: int, reason: str) -> bool;

def loop_problems -> list[str];

def in_loop(item: Item) -> bool;
