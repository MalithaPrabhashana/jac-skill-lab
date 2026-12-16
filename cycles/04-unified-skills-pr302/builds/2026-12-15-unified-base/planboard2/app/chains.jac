"""Walks along the waits: what holds an item up, what moves when it slips, and what is ready to start."""

obj Step {
    has item: Item,
        away: int;
}

walker Reach {
    has steps: dict[str, int] = {},
        found: list[Step] = [];

    def next_of(at: Item) -> list[Item];

    can spread with Item entry;
}

walker Upstream(Reach) {
    override def next_of(at: Item) -> list[Item];
}

walker Downstream(Reach) {
    override def next_of(at: Item) -> list[Item];
}

walker FirstUnowned(Upstream) {
    has origin: str = "",
        answer: Step | None = None;

    can judge with Item entry;
}

def ordered(found: list[Step]) -> list[Step];

def blockers(item: Item) -> list[Step];

def dependents(item: Item) -> list[Step];

def nearest_unowned(item: Item) -> Step | None;

def ready_items(plan: Plan) -> list[Item];

walker Trail {
    has goal: str,
        seen: set[str] = set(),
        parent: dict[str, Item] = {},
        last: Item | None = None;

    can step with Item entry;
}

def trail(start: Item, goal: Item) -> list[Item];

def loop_through(after: Item, before: Item) -> list[Item];

def tangled(plan: Plan) -> list[Item];

def loops(plan: Plan) -> list[list[Item]];

def loop_text(cycle: list[Item]) -> str;
