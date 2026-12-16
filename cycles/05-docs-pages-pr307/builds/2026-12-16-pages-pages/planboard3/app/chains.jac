"""Chains of waits: what holds an item up, what moves when it slips, what is ready, and the loops."""

walker Reach {
    has backward: bool = False,
        steps: dict[str, int] = {},
        found: list[Item] = [];

    can step with Item entry;
}

walker FirstUnowned {
    has steps: dict[str, int] = {},
        hit: Item | None = None,
        distance: int = 0;

    can step with Item entry;
}

walker Trace {
    has goal: str,
        parent: dict[str, Item] = {},
        hit: bool = False;

    can step with Item entry;
}

obj Step {
    has item: Item,
        steps: int;
}

def reach(start: Item, backward: bool) -> list[Step];

def upstream(it: Item) -> list[Step];

def downstream(it: Item) -> list[Step];

def nearest_unowned(it: Item) -> Step | None;

def path_between(start: Item, goal: Item) -> list[Item];

def loop_if_waits(it: Item, other: Item) -> list[str];

def loop_through(it: Item) -> list[str];

def find_loops -> list[list[str]];

def ready_items -> list[Item];
