"""Chains of waits: walkers that follow WaitsFor edges any distance back or forward, each item once, loops or not."""

walker PathFinder {
    has goal: Item,
        seen: set[str] = set(),
        parent: dict[str, Item] = {},
        found: bool = False;

    can step with Item entry;
}

def wait_path(start: Item, goal: Item) -> list[Item];

def loop_text(names: list[str]) -> str;

def safe_wait(it: Item, prereq: Item, gap: int, reason: str);

obj Reach {
    has it: Item,
        steps: int;
}

walker Spread {
    has forward: bool = False,
        seen: set[str] = set(),
        steps: dict[str, int] = {},
        found: list[Reach] = [];

    can step with Item entry;
}

walker FirstUnowned {
    has seen: set[str] = set(),
        steps: dict[str, int] = {},
        found: Reach | None = None;

    can step with Item entry;
}

def blocked_by(it: Item) -> list[Reach];

def impact(it: Item) -> list[Reach];

def has_owner(it: Item) -> bool;

def unowned(it: Item) -> Reach | None;

def ready -> list[Item];

def find_loops -> list[list[str]];

def loop_through(it: Item) -> list[str];
