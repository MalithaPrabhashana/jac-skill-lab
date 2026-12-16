"""Chains of waits: what holds an item up, what moves when it slips, what is ready, and the loops a plan has."""

obj Reached {
    has item: Item,
        steps: int;
}

walker Reach {
    has forward: bool = False,
        open_only: bool = False,
        steps: dict[str, int] = {},
        found: list[Reached] = [];

    can step with Item entry;
}

walker FindUnowned {
    has steps: dict[str, int] = {},
        hit: Reached | None = None;

    can step with Item entry;
}

def sorted_reached(found: list[Reached]) -> list[Reached];

def blocked_by(it: Item) -> list[Reached];

def impact(it: Item) -> list[Reached];

def ready -> list[Item];

def unowned(it: Item) -> Reached | None;

def path_to(start: Item, goal: Item) -> list[Item];

def loop_through(it: Item) -> list[Item];

def would_loop(called: str, on: str) -> list[Item];

def find_loops -> list[list[Item]];

def loop_text(loop: list[Item]) -> str;
