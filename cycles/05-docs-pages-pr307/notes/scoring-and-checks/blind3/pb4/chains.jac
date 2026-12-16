"""Questions about chains of waits: what holds an item up, what moves with it, what is ready, and where the loops are."""

walker Reach {
    has start: str = "",
        depth: dict[str, int] = {},
        found: list[Item] = [],
        seen: set[str] = set(),
        loops_back: bool = False;

    def onward(at: Item) -> list[Item];

    can step with Item entry;
}

walker ReachForward(Reach) {
    override def onward(at: Item) -> list[Item];
}

walker FirstUnowned {
    has plan: Plan,
        start: str = "",
        seen: set[str] = set(),
        hit: Item | None = None;

    can step with Item entry;
}

walker PathBack {
    has goal: str,
        came_from: dict[str, Item] = {},
        seen: set[str] = set(),
        reached: bool = False;

    can step with Item entry;
}

obj Step {
    has item: Item,
        steps: int;
}

def ranked(w: Reach) -> list[Step];

def blocked_by(it: Item) -> list[Step];

def impact(it: Item) -> list[Step];

def ready(plan: Plan) -> list[Item];

def unowned(plan: Plan, it: Item) -> Item | None;

def path_between(start: Item, goal: Item) -> list[Item];

def loop_if_waits(it: Item, before: Item) -> list[Item];

def loops(plan: Plan) -> list[list[Item]];

def loop_text(cycle: list[Item]) -> str;
