"""Chains of waits: what holds an item up, what slips with it, what is ready, and loops."""

obj Reached {
    has it: Item,
        steps: int;
}

walker Reach {
    has upstream: bool = True,
        steps: dict[str, int] = {},
        found: list[Reached] = [];

    can step with Item entry;
}

walker FindUnowned {
    has seen: set[str] = set(),
        start: str = "",
        found: Item | None = None,
        steps: dict[str, int] = {};

    can step with Item entry;
}

walker FindPath {
    has target: str,
        parent: dict[str, Item] = {},
        seen: set[str] = set(),
        reached: bool = False;

    can step with Item entry;
}

def blocked_by(it: Item) -> list[Reached];
def impact(it: Item) -> list[Reached];
def unowned(it: Item) -> Reached | None;
def is_unowned(it: Item) -> bool;
def ready(plan: Plan) -> list[Item];
def path_up(src: Item, dst: Item) -> list[Item];
def loop_if_waits(waiter: Item, on: Item) -> list[Item];
def find_loops(plan: Plan) -> list[list[Item]];
def loop_text(cycle: list[Item]) -> str;
def add_wait(waiter: Item, on: Item, gap: int, reason: str) -> bool;
