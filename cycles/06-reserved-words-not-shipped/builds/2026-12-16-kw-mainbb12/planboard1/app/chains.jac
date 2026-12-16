"""Chains of waits: what holds an item up, what moves when it slips, and loops among waits."""

obj Step {
    has item: Item,
        steps: int;
}

walker Reach {
    has forward: bool = True,
        seen: set[str] = set(),
        steps: dict[str, int] = {},
        found: list[Item] = [];

    can spread with Item entry;
}

walker FindUnowned {
    has seen: set[str] = set(),
        steps: dict[str, int] = {},
        result: Step | None = None;

    can search with Item entry;
}

walker FindPath {
    has goal: Item,
        seen: set[str] = set(),
        came_from: dict[str, Item] = {},
        reached: bool = False;

    can search with Item entry;
}

def reach(i: Item, forward: bool) -> list[Step];

def blockers(i: Item) -> list[Step];

def impacted(i: Item) -> list[Step];

def ready_items(plan: Plan) -> list[Item];

def unowned_before(i: Item) -> Step | None;

def path_between(start: Item, goal: Item) -> list[Item];

def loops(plan: Plan) -> list[list[Item]];

def loop_text(loop: list[Item]) -> str;
