"""Chains of waiting: what holds an item up, what moves when it slips, what is ready, and loops."""

walker Chain {
    has steps: dict[str, int] = {},
        found: list[Item] = [];

    def onward(i: Item) -> list[Item];

    can step with Item entry;
}

walker Slips(Chain) {
    override def onward(i: Item) -> list[Item];
}

walker Unowned(Chain) {
    has hit: Item | None = None;

    can look with Item entry;
}

walker PathBack {
    has goal: Item,
        parent: dict[str, Item] = {},
        seen: set[str] = set(),
        reached: bool = False;

    can step with Item entry;
}

def with_steps(w: Chain) -> list[tuple[Item, int]];

def blocked_by(i: Item) -> list[tuple[Item, int]];

def impact(i: Item) -> list[tuple[Item, int]];

def nearest_unowned(i: Item) -> tuple[Item, int] | None;

def ready_items(plan: Plan) -> list[Item];

def loop_from(start: Item, through: Item) -> list[Item];

def loop_if_waits(a: Item, b: Item) -> list[Item];

def loops_in(plan: Plan) -> list[list[Item]];

def loop_text(loop: list[Item]) -> str;
