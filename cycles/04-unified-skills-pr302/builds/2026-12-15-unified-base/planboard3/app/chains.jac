"""Chains of waits: what holds an item up, what moves when it slips, what is ready, and the nearest item with no owner.

Every walk keeps a record of the items it has reached, so a plan with shared items, many paths or a loop is walked
once per item and never hangs.
"""

obj Step {
    has it: Item,
        steps: int;
}

walker Reach {
    has upstream: bool = True,
        depth: dict[str, int] = {},
        found: list[Item] = [];

    can step with Item entry;
}

walker FindUnowned {
    has state: dict[str, bool] = {},
        depth: dict[str, int] = {},
        hit: Item | None = None,
        steps: int = 0;

    can step with Item entry;
}

def by_name(its: list[Item]) -> list[Item];

def walk(called: str, upstream: bool) -> list[Step];

def blocked_by(called: str) -> list[Step];

def impact(called: str) -> list[Step];

def ready -> list[Item];

def unowned(called: str) -> Step | None;
